import 'models/effect.dart';

/// Something that must be true before a reaction can happen.
///
/// Example: {"kind": "minTemperature", "value": 100}
class Condition {
  final String kind;
  final double value;

  const Condition({required this.kind, required this.value});

  factory Condition.fromJson(Map<String, dynamic> json) {
    return Condition(
      kind: json['kind'] as String,
      value: (json['value'] as num).toDouble(),
    );
  }
}

/// One reaction the engine knows about (loaded from reactions.json).
class Reaction {
  final String id; // e.g. "bicarb_vinegar"
  final String type; // teaching label only. The engine ignores it.
  final Map<String, int> reactants; // species id -> coefficient
  final Map<String, int> products; // species id -> coefficient
  final double rate; // fraction of available extent consumed per second
  final List<Condition> conditions; // empty = reacts on contact
  final List<Effect> effects;

  const Reaction({
    required this.id,
    required this.type,
    required this.reactants,
    required this.products,
    required this.rate,
    required this.conditions,
    required this.effects,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    try {
      return Reaction(
        id: id,
        type: json['type'] as String,
        reactants: _toIntMap(json['reactants']),
        products: _toIntMap(json['products']),
        rate: (json['rate'] as num).toDouble(),
        conditions: (json['conditions'] as List<dynamic>? ?? [])
            .map((c) => Condition.fromJson(c as Map<String, dynamic>))
            .toList(),
        effects: (json['effects'] as List<dynamic>? ?? [])
            .map((e) => Effect.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      // Fail loudly, and say WHICH reaction is broken.
      throw FormatException('Bad reaction "$id": $e');
    }
  }

  static Map<String, int> _toIntMap(dynamic raw) {
    final map = raw as Map<String, dynamic>;
    return map.map((speciesId, coeff) => MapEntry(speciesId, coeff as int));
  }
}