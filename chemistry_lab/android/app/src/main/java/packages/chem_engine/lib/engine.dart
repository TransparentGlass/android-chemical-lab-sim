import 'dart:math';

import 'models/mixture.dart';
import 'models/reaction.dart';

class ReactionEngine {
  /// Extents below this are finished off in one go, so reactions can end.
  static const _tail = 1e-6;
  static const _epsilon = 1e-12;

  final List<Reaction> reactions;

  ReactionEngine(Iterable<Reaction> all)
    : reactions = all.toList()
        ..sort((a, b) {
          final byRate = b.rate.compareTo(a.rate);
          return byRate != 0 ? byRate : a.id.compareTo(b.id);
        }) {
    for (final reaction in reactions) {
      if (!reaction.rate.isFinite || reaction.rate < 0) {
        throw ArgumentError.value(
          reaction.rate,
          'rate',
          'Reaction "${reaction.id}" rate must be finite and non-negative',
        );
      }
    }
  }

  StepResult step(Mixture mixture, double dt) {
    if (!dt.isFinite || dt < 0) {
      throw ArgumentError.value(dt, 'dt', 'Must be finite and non-negative');
    }

    final active = reactions
        .where(
          (reaction) =>
              _maxExtent(reaction, mixture) > _epsilon &&
              reaction.conditions.every(
                (condition) => _conditionIsMet(condition, mixture),
              ),
        )
        .toList();

    final events = <ReactionEvent>[];
    for (final reaction in active) {
      final maxExtent = _maxExtent(reaction, mixture);
      if (maxExtent <= _epsilon) continue;

      final extent = dt == 0 || reaction.rate == 0
          ? 0.0
          : maxExtent < _tail
          ? maxExtent
          : maxExtent * min(1.0, reaction.rate * dt);
      if (extent <= _epsilon) continue;

      reaction.reactants.forEach((id, coefficient) {
        final left = mixture.amountOf(id) - coefficient * extent;
        mixture.moles[id] = left < _epsilon ? 0.0 : left;
      });
      reaction.products.forEach(
        (id, coefficient) => mixture.add(id, coefficient * extent),
      );
      events.add(ReactionEvent(reaction, extent));
    }
    return StepResult(events);
  }

  bool _conditionIsMet(Condition condition, Mixture mixture) {
    switch (condition.kind) {
      case 'minTemperature':
        return mixture.temperature >= condition.value;
      case 'maxTemperature':
        return mixture.temperature <= condition.value;
      default:
        throw UnsupportedError(
          'Unsupported reaction condition "${condition.kind}"',
        );
    }
  }

  double _maxExtent(Reaction reaction, Mixture mixture) {
    if (reaction.reactants.isEmpty) {
      throw StateError('Reaction "${reaction.id}" has no reactants');
    }
    if (reaction.reactants.values.any((coefficient) => coefficient <= 0)) {
      throw StateError(
        'Reaction "${reaction.id}" has a non-positive reactant coefficient',
      );
    }

    return reaction.reactants.entries
        .map((entry) => mixture.amountOf(entry.key) / entry.value)
        .reduce((a, b) => a < b ? a : b);
  }
}

class ReactionEvent {
  final Reaction reaction;
  final double extent;

  const ReactionEvent(this.reaction, this.extent);
}

class StepResult {
  final List<ReactionEvent> events;

  const StepResult(this.events);

  bool get nothingHappened => events.isEmpty;
}
