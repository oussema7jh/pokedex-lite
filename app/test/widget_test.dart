import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:pokedex_lite/main.dart';
import 'package:pokedex_lite/models/pokemon.dart';
import 'package:pokedex_lite/providers/dex.dart';
import 'package:pokedex_lite/services/catalog.dart';
import 'package:pokedex_lite/services/storage.dart';

class Memory extends Storage {
  final data = <String, String>{};
  @override
  Future<void> write(String key, List<Pokemon> list) async {
    data[key] = jsonEncode(list);
  }

  @override
  Future<List<Pokemon>> read(String key) async => [
    for (final j in jsonDecode(data[key] ?? '[]')) Pokemon.fromJson(j),
  ];
}

final names = [
  'bulbasaur',
  'ivysaur',
  'venusaur',
  for (int i = 4; i <= 21; i++) 'example$i',
];
Catalog mock(List<Uri> log) => Catalog(
  MockClient((req) async {
    final url = req.url;
    log.add(url);
    final last = url.pathSegments.last;
    final offset = int.parse(url.queryParameters['offset'] ?? '0');
    final limit = int.parse(url.queryParameters['limit'] ?? '20');
    final rows = names.map((n) => {'name': n});
    if (last == 'pokemon') {
      return Response(
        jsonEncode({
          'results': rows.skip(offset).take(limit).toList(),
          'next': offset + limit < names.length ? 'next' : null,
        }),
        200,
      );
    }
    if (last == 'grass') {
      return Response(
        jsonEncode({
          'pokemon': [
            for (final row in rows.take(3)) {'pokemon': row},
          ],
        }),
        200,
      );
    }
    return Response(
      jsonEncode({
        'name': last,
        'id': names.indexOf(last) + 1,
        'height': 7,
        'weight': 69,
        'types': [
          {
            'type': {'name': 'grass'},
          },
        ],
        'sprites': {
          'other': {'official-artwork': {}},
        },
        'stats': [
          {
            'stat': {'name': 'hp'},
            'base_stat': 45,
          },
        ],
      }),
      200,
    );
  }),
);
void main() {
  test('pagination uses twenty per page and stops at the end', () async {
    final log = <Uri>[];
    final d = Dex(mock(log), Memory());
    await d.start();
    expect(d.items.length, 20);
    await d.load();
    await d.load();
    expect(d.items.length, 21);
    expect(
      log
          .lastWhere((u) => u.path.endsWith('/pokemon'))
          .queryParameters['offset'],
      '20',
    );
    expect(d.more, false);
  });
  test(
    'team survives restart and rejects seventh member until removal',
    () async {
      final disk = Memory();
      final d = Dex(mock([]), disk);
      await d.start();
      for (final p in d.items.take(6)) {
        expect(await d.toggle(p), isNull);
      }
      expect(await d.toggle(d.items[6]), isNotNull);
      final other = Dex(mock([]), disk);
      await other.restore();
      expect(other.team.length, 6);
      await other.toggle(d.items.first);
      await other.toggle(d.items[6]);
      expect(other.team.last.id, 7);
    },
  );
  test('failed connection shows cache and keeps team accessible', () async {
    final disk = Memory();
    final d = Dex(mock([]), disk);
    await d.start();
    await d.toggle(d.items.first);
    final offline = Dex(
      Catalog(MockClient((_) async => Response('', 503))),
      disk,
    );
    await offline.start();
    expect(offline.failed, true);
    expect(offline.items.length, 20);
    expect(offline.team.single.name, 'bulbasaur');
  });
  test('type and substring search work together', () async {
    final page = await mock([]).page(0, 'ivy', 'grass');
    expect(page.items.single.name, 'ivysaur');
  });
  testWidgets('debounced search, detail, team, theme and empty state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final log = <Uri>[];
    final d = Dex(mock(log), Memory())..start();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: d, child: const FieldGuide()),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'bulb');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'IVY');
    await tester.pump(const Duration(milliseconds: 360));
    await tester.pumpAndSettle();
    expect(log.where((u) => u.query.contains('10000')).length, 1);
    expect(find.text('Bulbasaur'), findsNothing);
    await tester.tap(find.text('Ivysaur'));
    await tester.pumpAndSettle();
    expect(find.text('Base stats'), findsOneWidget);
    await tester.tap(find.text('Add to team'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('My team'));
    await tester.pumpAndSettle();
    expect(find.text('Ivysaur'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch theme'));
    await tester.pumpAndSettle();
    expect(d.mode, ThemeMode.dark);
    await tester.tap(find.byTooltip('Remove from team'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Pokédex'), findsOneWidget);
  });
}
