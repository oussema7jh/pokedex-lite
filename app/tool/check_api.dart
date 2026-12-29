import 'dart:io';
import 'package:http/http.dart';
import 'package:pokedex_lite/services/catalog.dart';

Future<void> main() async {
  final client = Client();
  try {
    final catalog = Catalog(client);
    final first = await catalog.page(0, '', '');
    final search = await catalog.page(0, 'pikachu', 'electric');
    if (first.items.length != 20 ||
        !first.more ||
        first.items.first.stats.length != 6 ||
        !search.items.any((p) => p.name == 'pikachu')) {
      throw StateError('Unexpected API result');
    }
    final image = await client
        .get(Uri.parse(first.items.first.image!))
        .timeout(const Duration(seconds: 15));
    if (image.statusCode != 200) {
      throw StateError('Artwork unavailable');
    }
    stdout.writeln(
      'First 20 records, stats, electric filter, Pikachu search and artwork OK.',
    );
  } finally {
    client.close();
  }
}
