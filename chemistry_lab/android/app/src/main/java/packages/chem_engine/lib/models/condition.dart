
/// A rule that must be satisfied for a reaction to occur.
/// Checked before a reaction is applied to the system.
class Condition {
  /// The type of condition, e.g. "temperature", "pressure", etc.
  final String kind;
  /// Details about the condition, e.g. {"min": 300, "max": 500} for a temperature condition.
  final Map<String, dynamic> params;

  const Condition({required this.kind, required this.params});

  /// Creates a [Condition] from a JSON object.
  factory Condition.fromJson(Map<String, dynamic> json) {
    final params = Map<String, dynamic>.from(json)..remove('kind');
    return Condition(
      kind: json['kind'] as String,
      params: params,
    );
  }
}