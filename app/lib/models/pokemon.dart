typedef Json = Map<String, dynamic>;

class Pokemon {
  final int id, height, weight;
  final String name;
  final String? image;
  final List<String> types;
  final Map<String, int> stats;
  Pokemon(
    this.id,
    this.name,
    this.types,
    this.height,
    this.weight,
    this.image,
    this.stats,
  );
  String get number => '#${id.toString().padLeft(3, '0')}';
  String get title =>
      name.split('-').map((s) => s[0].toUpperCase() + s.substring(1)).join(' ');
  factory Pokemon.fromApi(Json j) => Pokemon(
    j['id'],
    j['name'],
    [for (final t in j['types']) t['type']['name']],
    j['height'],
    j['weight'],
    j['sprites']['other']['official-artwork']['front_default'] ??
        j['sprites']['front_default'],
    {for (final s in j['stats']) s['stat']['name']: s['base_stat']},
  );
  factory Pokemon.fromJson(Json j) => Pokemon(
    j['id'],
    j['name'],
    List<String>.from(j['types']),
    j['height'],
    j['weight'],
    j['image'],
    Map<String, int>.from(j['stats']),
  );
  Json toJson() => {
    'id': id,
    'name': name,
    'types': types,
    'height': height,
    'weight': weight,
    'image': image,
    'stats': stats,
  };
}
