# Pokédex Lite

A Flutter app for browsing Pokémon, checking their stats and building a team of up to six.

By **Oussema Braham** and **Lyna Ben Abedrahmen**, GLSI 3.

**[Open the live app](https://oussema7jh.github.io/pokedex-lite/)** (phone or computer, no install and no account)

**[Download the Android app (APK, 50 MB)](https://github.com/oussema7jh/pokedex-lite/raw/main/pokedex-lite.apk)** (Android 7.0 or newer)

**[View the 3D presentation](https://oussema7jh.github.io/pokedex-lite/presentation/)** (use the arrow keys, best on a computer)

<p>
  <img src="screenshots/home.png" alt="Catalog with Pokémon cards" width="24%">
  <img src="screenshots/search.png" alt="Search results for char" width="24%">
  <img src="screenshots/detail.png" alt="Bulbasaur's details and base stats" width="24%">
  <img src="screenshots/team.png" alt="My team with three Pokémon" width="24%">
</p>

## Features

- **Catalog:** cards with number, artwork and types. Pokémon load 20 at a time as you scroll.
- **Search:** type any part of a name.
- **Type filter:** show one type, such as Fire or Water. It can be combined with a search.
- **Details:** height, weight and the six base stats (HP, Attack, Defense, Sp. Atk, Sp. Def, Speed).
- **My team:** bookmark up to six Pokémon. When the team is full, remove one before adding another.
- **Saved team:** your team is still there after you reload or close the app.
- **Light and dark themes:** follows your device at first, and you can switch with the button at the top.
- **Connection problems:** a Retry button appears, and the first page stays available if it was loaded before.

## How to test it

1. Open the [live app](https://oussema7jh.github.io/pokedex-lite/) and scroll past the first 20 Pokémon.
2. Search for `char`, then clear the search and choose the **Fire** filter.
3. Open a card to see its stats, then tap **Add to team**.
4. Open **My team**, reload the page and check that your team is still there.
5. Add six Pokémon and try a seventh. The app asks you to remove one first.

The first load can take several seconds. An internet connection is needed to fetch new Pokémon and artwork.

## Install on Android

1. On your phone, download [pokedex-lite.apk](https://github.com/oussema7jh/pokedex-lite/raw/main/pokedex-lite.apk).
2. Open the file. If Android asks, allow your browser to install unknown apps.
3. Tap **Install**, then open **Pokédex Lite**.

The APK is signed with a development key, so Android may show a warning. It is meant for testing and is not on the Play Store.

## How it works

| Part | Role |
| --- | --- |
| Screens and widgets | Material 3 interface: catalog, details and team |
| `Dex` (provider) | Holds the app state: search, filters, paging, theme and team |
| `Catalog` (service) | Fetches Pokémon from PokéAPI and remembers the ones already loaded |
| `Storage` (service) | Saves the team and the first page on the device as JSON |

**Saving a bookmark.** A tap calls `Dex.toggle`. It checks the six-member limit, asks `Storage` to write the new list, and updates the screens only after the write succeeds.

**Keeping search results in order.** The app waits 350 ms after the last keystroke. Each new search also gets a new version number, so a slow answer to an older search is ignored.

**Loading details.** Details are requested five at a time, with a 12-second limit per request.

## Built with

| Tool | Used for |
| --- | --- |
| [Flutter](https://flutter.dev/) 3.47.9 and Dart | App and interface |
| [provider](https://pub.dev/packages/provider) | State management |
| [http](https://pub.dev/packages/http) | Requests to PokéAPI |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Local storage |
| [cached_network_image](https://pub.dev/packages/cached_network_image) | Loading artwork |
| [PokéAPI](https://pokeapi.co/) | Pokémon data and artwork |

## Tests

Five automated tests pass. They cover paging, the team limit and storage, offline access, search combined with a type filter, and the main screen interactions.

## Current limits

- The web version is tested in Chrome. The Android APK builds, but it has not been tested on a device yet.
- The team is stored on your device (in the browser for the web version), so it does not follow you to another one. Clearing the site's or app's data deletes it.
- The chosen theme resets when the app is reloaded.

A possible next step is a comparison view showing two Pokémon side by side.

## Source code

The Flutter project is in [`app/`](app/). Start with the [code guide](app/docs/CODE_GUIDE.md), which explains the layers, the Home screen and the state management.

| Path | Contents |
| --- | --- |
| [`app/lib/screens`](app/lib/screens) | Home and Detail screens |
| [`app/lib/widgets`](app/lib/widgets) | Reusable widgets |
| [`app/lib/providers`](app/lib/providers) | `Dex`, the app state |
| [`app/lib/services`](app/lib/services) | PokéAPI requests and local storage |
| [`app/lib/models`](app/lib/models) | The `Pokemon` class |
| [`app/test`](app/test) | Automated tests |
| `presentation/` | 3D presentation |
| `pokedex-lite.apk` | Android app |
| Other files in the root | Compiled web version served by GitHub Pages |

To run it with Flutter 3.47.9 or a compatible version:

```sh
git clone https://github.com/oussema7jh/pokedex-lite.git
cd pokedex-lite/app
flutter pub get
flutter run -d chrome
```

## Credits

Data and artwork come from [PokéAPI](https://pokeapi.co/). This is an unofficial educational project. Pokémon and its artwork belong to their respective rights holders.
