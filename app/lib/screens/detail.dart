import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../widgets/specimen.dart';

class Detail extends StatelessWidget {
  final Pokemon p;
  const Detail(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    final color = tint(context, p.types.first);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    const labels = {
      'hp': 'HP',
      'attack': 'Attack',
      'defense': 'Defense',
      'special-attack': 'Sp. Atk',
      'special-defense': 'Sp. Def',
      'speed': 'Speed',
    };
    return Scaffold(
      backgroundColor: color,
      appBar: AppBar(
        backgroundColor: color,
        title: Text(p.number),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              children: [
                Text(
                  p.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge!.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Types(p),
                SizedBox(
                  height:
                      MediaQuery.sizeOf(context).height.clamp(560, 940) * .26,
                  child: Artwork(p),
                ),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          for (final measure in [
                            ('Height', '${p.height / 10} m'),
                            ('Weight', '${p.weight / 10} kg'),
                          ])
                            Column(
                              children: [
                                Text(measure.$1),
                                Text(
                                  measure.$2,
                                  style: theme.textTheme.titleLarge!.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const Divider(height: 32),
                      Text(
                        'Base stats',
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      for (final stat in p.stats.entries)
                        Padding(
                          padding: const EdgeInsets.only(top: 9),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 76,
                                child: Text(labels[stat.key] ?? stat.key),
                              ),
                              SizedBox(
                                width: 42,
                                child: Text(
                                  '${stat.value}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 750),
                                  curve: Curves.easeOutCubic,
                                  tween: Tween(
                                    begin: 0,
                                    end: (stat.value / 255).clamp(0.0, 1.0),
                                  ),
                                  builder: (_, v, child) =>
                                      LinearProgressIndicator(
                                        value: v,
                                        minHeight: 9,
                                        borderRadius: BorderRadius.circular(9),
                                        color: accent(p.types.first),
                                        backgroundColor: theme
                                            .colorScheme
                                            .surfaceContainerHighest,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 22),
                      SizedBox(height: 50, child: TeamButton(p, large: true)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
