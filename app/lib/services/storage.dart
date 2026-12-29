import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pokemon.dart';

class Storage {
  late final prefs = SharedPreferencesAsync();
  Future<List<Pokemon>> read(String key) async {
    final data = await prefs.getString(key);
    return data == null
        ? []
        : [for (final j in jsonDecode(data)) Pokemon.fromJson(j)];
  }

  Future<void> write(String key, List<Pokemon> list) =>
      prefs.setString(key, jsonEncode(list));
}
