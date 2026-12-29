# Code guide: Pokédex Lite

Oussema Braham and Lyna Ben Abedrahmen · GLSI 3

About 900 lines of Dart, split into layers. Each layer only talks to the one below it.

```
Screens and widgets   what you see         lib/screens, lib/widgets
        ↓ calls methods      ↑ rebuilds on notifyListeners()
Dex (ChangeNotifier)  the app's state      lib/providers/dex.dart
        ↓
Catalog and Storage   internet and disk    lib/services
        ↓
Pokemon               the data             lib/models/pokemon.dart
```

## The files

| File | What it does |
| --- | --- |
| `main.dart` | Creates one `Dex`, gives it to the whole app with `ChangeNotifierProvider`, defines the light and dark themes |
| `models/pokemon.dart` | The `Pokemon` class. `fromApi` reads PokéAPI's format, `toJson` and `fromJson` are used for saving |
| `services/catalog.dart` | Downloads Pokémon, 20 per page, details five at a time, 12-second limit per request |
| `services/storage.dart` | Reads and writes lists of Pokémon as JSON text with `shared_preferences` |
| `providers/dex.dart` | State: list, team, search text, type, loading, error, theme |
| `screens/home.dart` | Catalog and My team (the same screen, with a `team` true/false switch) |
| `screens/detail.dart` | One Pokémon: types, artwork, height, weight, stats |
| `widgets/specimen.dart` | Reusable widgets: `Artwork`, `Types`, `TeamButton` |

## One screen: Home

File: `lib/screens/home.dart`

1. `context.watch<Dex>()` (line 32) gets the state and rebuilds the screen whenever it changes.
2. `list = team ? d.team : d.items` chooses which Pokémon to show.
3. The page is a `Scaffold`. Its body is a `Column`: title row, search field, type chips, then the grid. The navigation bar is at the bottom.
4. `content()` (line 59) decides what goes in the middle: a loading circle, an error with **Retry**, an empty message, or the grid.
5. `GridView.builder` (line 89) builds only the cards near the visible area. The number of columns depends on the width.
6. When a card among the last four is built, the screen calls `d.load()` (line 111) to get the next page. That is the infinite scroll.
7. Tapping a card opens `Detail` with `Navigator.push` (line 121).

**Why is Home a `StatefulWidget`?** It keeps things only this screen needs: the selected tab, the search text controller and the scroll controller. `dispose()` releases the controllers.

## State management: Provider

File: `lib/providers/dex.dart`

- **`ChangeNotifier`**: `Dex` holds the state and calls `notifyListeners()` when it changes.
- **`ChangeNotifierProvider`** (`main.dart`, line 10): makes the same `Dex` available to every screen.
- **`context.watch<Dex>()`**: reads the state and rebuilds the widget on every change.
- **`context.select`** (`main.dart`, line 54): rebuilds only when one value changes, here the theme.

**Example: tapping a bookmark**

1. `TeamButton` calls `d.toggle(p)`.
2. `toggle` (line 55) refuses if the team already has six members and this Pokémon is not one of them.
3. It makes a new list, with the Pokémon added or removed.
4. It writes the list to the device **first**, and only then changes `team`. If saving fails, the screen still shows the real saved team.
5. `notifyListeners()` rebuilds the bookmark, the `n / 6` counter and My team.

**Example: searching**

1. Each keystroke calls `filter(..., debounce: true)` (line 79). It cancels the old timer and starts a new 350 ms one, so the app does not send a request per letter.
2. `_version` increases on every search. `load()` (line 100) remembers the version it started with. If the version has changed when the answer arrives, the answer is ignored. An old slow answer can never replace a newer one.

## Questions you may be asked

**Why Provider and not only `setState`?**
The team is used in several places: cards, detail screen, counter and My team. With `setState` we would have to pass it by hand between screens. Provider gives them one shared state.

**What stays in `setState`?**
Only the selected tab in Home, because no other screen needs it.

**What is a `Future` and `async` / `await`?**
A `Future` is a result that arrives later, such as an internet answer. `await` waits for it without freezing the interface.

**How are details loaded faster?**
`Future.wait` in `catalog.dart` (line 51) runs five requests at the same time. Pokémon already downloaded are kept in `_cache`.

**How does search by part of a name work?**
PokéAPI has no such search. We download the list of all names once, filter it with `contains`, then load details for 20 matches at a time.

**What happens without internet?**
`failed` becomes true and Retry appears. If the first page was saved earlier, it is shown. The team still opens, because it is stored on the device.

**What is the `Hero` widget?**
It animates the artwork from the card to the detail screen. Both use the same tag, the Pokémon's ID.

**Is there a difference between the web and Android versions?**
The Dart code is the same. One setting in `Artwork`, `ImageRenderMethodForWeb.HttpGet`, applies only on the web. It fixed images that turned black.

**What do the tests check?**
Five tests: paging, team limit and saving, no connection, search with a type filter, and the main screen interactions. They use a fake API, so they need no internet.

**What are the limits?**
The chosen theme is not saved, and the team stays on one device.

## Sharing the presentation

| Part | Slides | Speaker |
| --- | --- | --- |
| Project, search, team | 1 to 3 | Oussema |
| Interface and widget trees | 4 and 5 | Oussema |
| State management and search order | 6 and 7 | Lyna |
| Bug fix, tests, next steps | 8 to 10 | Lyna |

Both of you should be able to explain the Home screen and the bookmark example, because either one can be asked.
