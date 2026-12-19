/// A visual hint attached to a reaction (loaded from reactions.json).
///
/// The engine only REPORTS effects. The game layer decides how to draw them.
///
/// Examples:
///   {"kind": "gas", "species": "co2"}
///   {"kind": "temperature", "delta": -2}
class Effect {
  final String kind; // "gas", "precipitate", "colorChange", "temperature", ...
  final String? species; // which species it is about, if any
  final double? delta; // how much something changes, if any

  const Effect({required this.kind, this.species, this.delta});

  factory Effect.fromJson(Map<String, dynamic> json) {
    return Effect(
      kind: json['kind'] as String,
      species: json['species'] as String?,
      delta: (json['delta'] as num?)?.toDouble(),
    );
  }
}