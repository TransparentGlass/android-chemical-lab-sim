enum SpeciesState {
  solid,
  liquid,
  gas,
  aqueous
}

class Species {
  final String name, id, formula, color;
  final Map<String, int> atoms;
  final double molarMass;
  final SpeciesState state;


  const Species({
    required this.id,
    required this.name,
    required this.formula,
    required this.atoms,
    required this.molarMass,
    required this.state,
    required this.color,
  });

  factory Species.fromJson(Map<String, dynamic> json) {
    return Species(
      id: json['id'] as String,
      name: json['name'] as String,
      formula: json['formula'] as String,
      atoms: Map<String, int>.from(json['atoms'] as Map),
      molarMass: (json['molarMass'] as num).toDouble(),
      state: SpeciesState.values.byName(json['state'] as String),
      color: json['color'] as String,
    );
  }
}