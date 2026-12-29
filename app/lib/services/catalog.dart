import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

typedef PageResult = ({List<Pokemon> items, bool more});

class Catalog {
  final http.Client client;
  Catalog(this.client);
  static const size = 20;
  final _cache = <String, Pokemon>{};
  final _indexes = <String, List<String>>{};
  Future<Json> _get(String path) async {
    final r = await client
        .get(Uri.parse('https://pokeapi.co/api/v2/$path'))
        .timeout(const Duration(seconds: 12));
    if (r.statusCode != 200) {
      throw http.ClientException('HTTP ${r.statusCode}');
    }
    return jsonDecode(r.body);
  }

  Future<Pokemon> _detail(String name) async =>
      _cache[name] ??= Pokemon.fromApi(await _get('pokemon/$name'));
  Future<List<String>> _index(String type) async {
    if (type.isEmpty) {
      final j = await _get('pokemon?limit=10000');
      return [for (final row in j['results']) row['name']];
    }
    final j = await _get('type/$type');
    return [for (final row in j['pokemon']) row['pokemon']['name']];
  }

  Future<PageResult> page(int offset, String query, String type) async {
    List<String> names;
    bool more;
    if (query.isEmpty && type.isEmpty) {
      final j = await _get('pokemon?limit=$size&offset=$offset');
      names = [for (final row in j['results']) row['name']];
      more = j['next'] != null;
    } else {
      final all = _indexes[type] ??= await _index(type);
      final matches = all.where((n) => n.contains(query)).toList();
      names = matches.skip(offset).take(size).toList();
      more = matches.length > offset + size;
    }
    final items = <Pokemon>[];
    for (int i = 0; i < names.length; i += 5) {
      items.addAll(
        await Future.wait(
          names.sublist(i, min(i + 5, names.length)).map(_detail),
        ),
      );
    }
    return (items: items, more: more);
  }
}
