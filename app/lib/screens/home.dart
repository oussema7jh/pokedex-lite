import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dex.dart';
import '../widgets/specimen.dart';
import 'detail.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool team = false;
  final search = TextEditingController();
  final scroll = ScrollController();
  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void top() {
    if (scroll.hasClients) {
      scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = context.watch<Dex>();
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final list = team ? d.team : d.items;
    void clear() {
      search.clear();
      top();
      d.filter('', '');
    }

    void tab(int i) {
      FocusScope.of(context).unfocus();
      top();
      setState(() => team = i == 1);
    }

    Widget message(String title, String button, VoidCallback action) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.catching_pokemon, size: 60),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center),
          TextButton(onPressed: action, child: Text(button)),
        ],
      ),
    );
    Widget content() {
      if (!d.ready) {
        return const Center(child: CircularProgressIndicator());
      }
      if (team && d.storageError) {
        return message('Could not read your team.', 'Retry', d.restore);
      }
      if (list.isEmpty) {
        if (team) {
          return message(
            'Your team is empty. Bookmark up to six Pokémon.',
            'Explore Pokédex',
            () => tab(0),
          );
        }
        if (d.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (d.failed) {
          return message(
            'Could not reach PokéAPI. Check your connection.',
            'Retry',
            d.retry,
          );
        }
        return message('No matching Pokémon', 'Clear filters', clear);
      }
      return LayoutBuilder(
        builder: (context, box) {
          final columns = (box.maxWidth / 180).round().clamp(1, 5);
          return GridView.builder(
            controller: scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 232,
            ),
            itemCount: list.length,
            itemBuilder: (context, i) {
              if (!team &&
                  i >= list.length - 4 &&
                  !d.failed &&
                  d.more &&
                  !d.loading) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted &&
                      !team &&
                      !d.failed &&
                      identical(list, d.items)) {
                    d.load();
                  }
                });
              }
              final p = list[i];
              return Material(
                color: tint(context, p.types.first),
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => Detail(p))),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const SizedBox(width: 15),
                          Text(
                            p.number,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const Spacer(),
                          TeamButton(p),
                        ],
                      ),
                      Expanded(child: Artwork(p)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 5),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            p.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 19,
                              letterSpacing: -.5,
                            ),
                          ),
                        ),
                      ),
                      Types(p),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.catching_pokemon,
                        color: Color(0xffeb4352),
                        size: 34,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          team ? 'My team' : 'Pokédex',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 30,
                            letterSpacing: -1.3,
                          ),
                        ),
                      ),
                      Text(
                        '${d.team.length} / 6',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        tooltip: 'Switch theme',
                        onPressed: () => d.theme(!dark),
                        icon: Icon(
                          dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (!team) ...[
                    TextField(
                      controller: search,
                      autocorrect: false,
                      onChanged: (s) {
                        top();
                        d.filter(s, d.type, debounce: true);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search by name',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: search.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: clear,
                                icon: const Icon(Icons.close),
                                tooltip: 'Clear filters',
                              ),
                      ),
                    ),
                    SizedBox(
                      height: 62,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final t in ['', ...colors.keys])
                            Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: ChoiceChip(
                                showCheckmark: false,
                                avatar: t.isEmpty
                                    ? null
                                    : CircleAvatar(backgroundColor: accent(t)),
                                label: Text(
                                  t.isEmpty
                                      ? 'All types'
                                      : t[0].toUpperCase() + t.substring(1),
                                ),
                                selected: d.type == t,
                                onSelected: (on) {
                                  top();
                                  d.filter(search.text, on ? t : '');
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (!team && d.failed && list.isNotEmpty)
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Could not refresh the list.'),
                        ),
                        TextButton(
                          onPressed: d.retry,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  Expanded(child: content()),
                  if (!team && list.isNotEmpty && d.loading)
                    const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: team ? 1 : 0,
        onDestinationSelected: tab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Pokédex',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'My team',
          ),
        ],
      ),
    );
  }
}
