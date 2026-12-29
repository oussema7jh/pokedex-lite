import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart'
    show ImageRenderMethodForWeb;
import 'package:provider/provider.dart';
import '../models/pokemon.dart';
import '../providers/dex.dart';

const colors = <String, int>{
  'grass': 0xff62cfa2,
  'fire': 0xffff8c69,
  'water': 0xff6eb1fd,
  'electric': 0xffffd34c,
  'bug': 0xffb1d462,
  'normal': 0xffbfbaba,
  'poison': 0xffc593ea,
  'flying': 0xff95c8f7,
  'ground': 0xffdfb679,
  'rock': 0xffc7ae88,
  'fairy': 0xffffadd2,
  'fighting': 0xfff17977,
  'psychic': 0xfff589ad,
  'ghost': 0xffa495d3,
  'ice': 0xff82dedc,
  'dragon': 0xff898af1,
  'dark': 0xffa39290,
  'steel': 0xff98aebe,
};
Color accent(String type) => Color(colors[type] ?? 0xffbfbaba);
Color tint(BuildContext context, String type) => Color.lerp(
  Theme.of(context).colorScheme.surface,
  accent(type),
  Theme.of(context).brightness == Brightness.dark ? 0.28 : 0.41,
)!;

class Artwork extends StatelessWidget {
  final Pokemon p;
  const Artwork(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    const fallback = Icon(
      Icons.catching_pokemon,
      size: 60,
      color: Colors.black26,
    );
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.center,
      children: [
        const FittedBox(
          child: Icon(Icons.catching_pokemon, color: Colors.white30),
        ),
        Hero(
          tag: p.id,
          child: p.image == null
              ? fallback
              : CachedNetworkImage(
                  imageUrl: p.image!,
                  fit: BoxFit.contain,
                  // On web, the default HtmlImage mode turns each sprite into a
                  // GPU texture tied to the surface that first drew it. Drawing
                  // the cached image again elsewhere (search results, Hero to
                  // the detail screen, My team) then shows a black square.
                  // HttpGet decodes the downloaded bytes instead, so the image
                  // can be drawn anywhere. The sprite host allows CORS.
                  imageRenderMethodForWeb: ImageRenderMethodForWeb.HttpGet,
                  placeholder: (_, url) => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (_, url, e) => fallback,
                ),
        ),
      ],
    );
  }
}

class Types extends StatelessWidget {
  final Pokemon p;
  const Types(this.p, {super.key});
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final t in p.types)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: accent(t),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              t.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                letterSpacing: .7,
                color: Color(0xff191922),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    ),
  );
}

class TeamButton extends StatelessWidget {
  final Pokemon p;
  final bool large;
  const TeamButton(this.p, {super.key, this.large = false});
  @override
  Widget build(BuildContext context) {
    final d = context.watch<Dex>();
    final selected = d.contains(p);
    final label = selected ? 'Remove from team' : 'Add to team';
    final icon = Icon(
      selected ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
    );
    Future<void> press() async {
      final messenger = ScaffoldMessenger.of(context);
      final error = await d.toggle(p);
      if (error != null && messenger.mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
      }
    }

    final action = d.saving ? null : press;
    return large
        ? FilledButton.icon(onPressed: action, icon: icon, label: Text(label))
        : IconButton(tooltip: label, onPressed: action, icon: icon);
  }
}
