/// Everything currently in the beaker: a set of species and how many moles
/// of each, plus the temperature.
///
/// A mixture does not know any chemistry. The engine changes it.
class Mixture {
  /// species id -> moles
  final Map<String, double> moles;

  /// degrees Celsius
  double temperature;

  Mixture({Map<String, double>? moles, this.temperature = 25.0})
      : moles = moles ?? {};

  /// How many moles of [id] are present (0 if none).
  double amountOf(String id) => moles[id] ?? 0.0;

  /// Add [mol] moles of species [id] to the beaker.
  void add(String id, double mol) {
    if (mol < 0) {
      throw ArgumentError('Cannot add a negative amount ($mol mol of $id)');
    }
    moles[id] = amountOf(id) + mol;
  }

  /// An independent copy. Handy in tests: copy, step, compare before/after.
  Mixture copy() => Mixture(moles: Map.of(moles), temperature: temperature);
}