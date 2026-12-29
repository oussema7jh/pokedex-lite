# Pokédex Lite

Flutter mini-project · Subject 1 · Pristini GLSI 3 / BI 3

**Pair** — Oussema Braham and Lyna Ben Abedrahmen (GLSI 3)

Browse Pokémon in groups of 20. Type part of a name, choose a type, and open a card to see height, weight and six base stats. Bookmark up to six Pokémon. Remove one before adding a seventh.

<img src="docs/catalog.png" alt="Pokédex grid" width="30%"> <img src="docs/detail.png" alt="Base stats" width="30%"> <img src="docs/team.png" alt="My team in dark mode" width="30%">

## Run

Use Flutter 3.47.9 with Dart 3.13.7 or a compatible stable SDK. Open this folder in a terminal.

```sh
flutter pub get
flutter run -d chrome
```

For Android, install the Android SDK, finish the SDK license setup and check the toolchain using `flutter doctor`. Connect an Android phone with debugging enabled or start an emulator. Use `flutter devices` and then `flutter run -d DEVICE_ID`.

## Check and build

```sh
flutter analyze
flutter test
dart tool/check_api.dart
flutter build apk --release
```

The tests use a simulated API and in-memory storage. The separate live check needs internet. The Android build writes `build/app/outputs/flutter-apk/app-release.apk`. It uses Flutter's default development signing configuration for classroom installation.

## Code guide

See [docs/CODE_GUIDE.md](docs/CODE_GUIDE.md) for a longer explanation with line numbers and common questions.

- **models/pokemon.dart** converts PokéAPI records into compact JSON for local storage.
- **services/catalog.dart** uses http for PokéAPI, fetches up to five detail records concurrently, and reuses previously loaded records. Filtered searches use a name index and load matching details in groups of 20.
- **services/storage.dart** uses shared_preferences for team records and the first unfiltered page.
- **providers/dex.dart** uses provider and ChangeNotifier for pagination, a 350 ms search delay, stale response handling, theme selection and team membership.
- **screens/** and **widgets/** implement the Material 3 interface, Hero transitions and animated stats. cached_network_image loads artwork. Image availability offline depends on the platform cache.

## Demo

1. Open the empty team and return to the catalog. Scroll past entry 20.
2. Search for Pikachu, select Electric, open the result and explain the stat bars.
3. Add a member, switch themes and reopen the app to check the team.
4. Fill all six slots, attempt a seventh and then replace one member.
5. Disconnect and try a new search. Reconnect and use Retry.

Data and artwork come from [PokéAPI](https://pokeapi.co/). This is an unofficial educational project. Pokémon and its artwork belong to their respective rights holders.
