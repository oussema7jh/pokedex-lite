import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'providers/dex.dart';
import 'services/catalog.dart';
import 'services/storage.dart';
import 'screens/home.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => Dex(Catalog(http.Client()), Storage())..start(),
    child: const FieldGuide(),
  ),
);

class FieldGuide extends StatelessWidget {
  const FieldGuide({super.key});
  ThemeData theme(Brightness b) {
    final dark = b == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xffdf3646),
          brightness: b,
        ).copyWith(
          surface: Color(dark ? 0xff17191f : 0xfffaf9f6),
          onSurface: Color(dark ? 0xfffaf9f6 : 0xff20232c),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        height: 68,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pokédex Lite',
    debugShowCheckedModeBanner: false,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    themeMode: context.select<Dex, ThemeMode>((d) => d.mode),
    home: const Home(),
  );
}
