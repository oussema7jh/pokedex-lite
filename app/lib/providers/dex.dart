import 'dart:async';
import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/catalog.dart';
import '../services/storage.dart';

class Dex extends ChangeNotifier {
  Dex(this.api, this.disk);
  final Catalog api;
  final Storage disk;
  List<Pokemon> items = [], team = [];
  String query = '', type = '';
  bool loading = false,
      failed = false,
      more = true,
      saving = false,
      storageError = false,
      ready = false;
  ThemeMode mode = ThemeMode.system;
  int _version = 0;
  Timer? _timer;
  bool _closed = false;
  void _update() {
    if (!_closed) {
      notifyListeners();
    }
  }

  Future<void> start() async {
    await restore();
    if (!_closed) {
      await load();
    }
  }

  Future<void> restore() async {
    ready = false;
    storageError = false;
    _update();
    try {
      team = await disk.read('team');
    } catch (_) {
      storageError = true;
    }
    ready = true;
    _update();
  }

  void theme(bool dark) {
    mode = dark ? ThemeMode.dark : ThemeMode.light;
    _update();
  }

  bool contains(Pokemon p) => team.any((t) => t.id == p.id);
  Future<String?> toggle(Pokemon p) async {
    if (!ready || saving || storageError) {
      return 'Team storage unavailable';
    }
    if (!contains(p) && team.length >= 6) {
      return 'Team full. Remove a member first.';
    }
    final next = contains(p)
        ? team.where((t) => t.id != p.id).toList()
        : [...team, p];
    saving = true;
    _update();
    try {
      await disk.write('team', next);
      team = next;
      return null;
    } catch (_) {
      return 'Could not save your team. Try again.';
    } finally {
      saving = false;
      _update();
    }
  }

  void filter(String text, String selected, {bool debounce = false}) {
    _timer?.cancel();
    _version++;
    query = text.trim().toLowerCase().replaceAll(' ', '-');
    type = selected;
    items = [];
    failed = false;
    more = true;
    loading = false;
    if (debounce) {
      loading = true;
      _timer = Timer(const Duration(milliseconds: 350), () {
        loading = false;
        load();
      });
      _update();
    } else {
      load();
    }
  }

  Future<void> load() async {
    if (loading || !more || !ready || _closed) {
      return;
    }
    final version = _version;
    loading = true;
    failed = false;
    _update();
    final first = query.isEmpty && type.isEmpty && items.isEmpty;
    try {
      final result = await api.page(items.length, query, type);
      if (version != _version) {
        return;
      }
      items = [...items, ...result.items];
      more = result.more;
      if (first) {
        try {
          await disk.write('first', items);
        } catch (_) {
          /* Optional cache. */
        }
      }
    } catch (_) {
      if (version != _version) {
        return;
      }
      failed = true;
      if (first) {
        try {
          final cached = await disk.read('first');
          if (version == _version) {
            items = cached;
          }
        } catch (_) {
          /* Retry remains available. */
        }
      }
    } finally {
      if (version == _version) {
        loading = false;
        _update();
      }
    }
  }

  void retry() {
    if (failed) {
      filter(query, type);
    }
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    api.client.close();
    super.dispose();
  }
}
