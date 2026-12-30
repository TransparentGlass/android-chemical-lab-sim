import 'package:chem_engine/chem_engine.dart';

import 'package:test/test.dart';

Reaction _reaction({
  String id = 'test_reaction',
  String conditionKind = 'minTemperature',
  double conditionValue = 0,
  double rate = 0.5,
  Map<String, int> reactants = const {'a': 1},
  Map<String, int> products = const {'b': 1},
  List<Condition>? conditions,
}) {
  return Reaction(
    id: id,
    type: 'test',
    reactants: reactants,
    products: products,
    rate: rate,
    conditions:
        conditions ?? [Condition(kind: conditionKind, value: conditionValue)],
    effects: const [],
  );
}

void main() {
  group('ReactionEngine', () {
    test(
      'consumes reactants and produces products for the calculated extent',
      () {
        final mixture = Mixture(moles: {'a': 2});
        final reaction = _reaction();

        final result = ReactionEngine([reaction]).step(mixture, 1);

        expect(mixture.amountOf('a'), closeTo(1, 1e-12));
        expect(mixture.amountOf('b'), closeTo(1, 1e-12));
        expect(result.events, hasLength(1));
        expect(result.events.single.reaction, same(reaction));
        expect(result.events.single.extent, closeTo(1, 1e-12));
        expect(result.nothingHappened, isFalse);
      },
    );

    test('uses the limiting reactant and stoichiometric coefficients', () {
      final mixture = Mixture(moles: {'a': 3, 'b': 1, 'product': 4});
      final reaction = _reaction(
        rate: 2,
        reactants: const {'a': 2, 'b': 1},
        products: const {'product': 2, 'other': 1},
      );

      final result = ReactionEngine([reaction]).step(mixture, 0.5);

      expect(result.events.single.extent, 1);
      expect(mixture.amountOf('a'), 1);
      expect(mixture.amountOf('b'), 0);
      expect(mixture.amountOf('product'), 6);
      expect(mixture.amountOf('other'), 1);
    });

    test('does not react when any required reactant is absent', () {
      final mixture = Mixture(moles: {'a': 5});

      final result = ReactionEngine([
        _reaction(reactants: const {'a': 1, 'b': 1}),
      ]).step(mixture, 10);

      expect(result.nothingHappened, isTrue);
      expect(mixture.moles, {'a': 5});
    });

    test('uses reaction rate order and recalculates remaining extent', () {
      final slower = _reaction(
        id: 'slower',
        rate: 0.5,
        products: const {'x': 1},
      );
      final faster = _reaction(
        id: 'faster',
        rate: 0.75,
        products: const {'y': 1},
      );
      final mixture = Mixture(moles: {'a': 2});

      final result = ReactionEngine([slower, faster]).step(mixture, 1);

      expect(result.events.map((event) => event.reaction.id), [
        'faster',
        'slower',
      ]);
      expect(result.events.map((event) => event.extent), [1.5, 0.25]);
      expect(mixture.amountOf('a'), 0.25);
      expect(mixture.amountOf('y'), 1.5);
      expect(mixture.amountOf('x'), 0.25);
    });

    test(
      'sorts reactions deterministically without mutating the input list',
      () {
        final input = [
          _reaction(id: 'z', rate: 0.5),
          _reaction(id: 'b', rate: 1),
          _reaction(id: 'a', rate: 0.5),
        ];

        final engine = ReactionEngine(input);

        expect(engine.reactions.map((reaction) => reaction.id), [
          'b',
          'a',
          'z',
        ]);
        expect(input.map((reaction) => reaction.id), ['z', 'b', 'a']);
      },
    );

    test('does not react for zero time or a zero reaction rate', () {
      for (final reaction in [_reaction(rate: 1), _reaction(rate: 0)]) {
        final mixture = Mixture(moles: {'a': 2});

        final result = ReactionEngine([reaction])
            .step(mixture, reaction.rate == 0 ? 1 : 0);

        expect(result.nothingHappened, isTrue);
        expect(mixture.moles, {'a': 2});
      }
    });

    test(
      'completes a positive sub-tail extent even with a small time step',
      () {
        final mixture = Mixture(moles: {'a': 5e-7});

        final result = ReactionEngine([_reaction(rate: 1)]).step(mixture, 1e-9);

        expect(result.events.single.extent, 5e-7);
        expect(mixture.amountOf('a'), 0);
        expect(mixture.amountOf('b'), 5e-7);
      },
    );

    test('ignores extents at or below the numerical epsilon', () {
      for (final amount in [0.0, 1e-12]) {
        final mixture = Mixture(moles: {'a': amount});

        final result = ReactionEngine([_reaction(rate: 1)]).step(mixture, 1);

        expect(result.nothingHappened, isTrue);
        expect(mixture.amountOf('a'), amount);
        expect(mixture.amountOf('b'), 0);
      }
    });

    test('caps a fast reaction at the available extent', () {
      final mixture = Mixture(moles: {'a': 2});

      final result = ReactionEngine([_reaction(rate: 2)]).step(mixture, 1);

      expect(result.events.single.extent, 2);
      expect(mixture.amountOf('a'), 0);
      expect(mixture.amountOf('b'), 2);
    });

    test('honors minimum and maximum temperature conditions', () {
      final reaction = Reaction(
        id: 'temperature_window',
        type: 'test',
        reactants: const {'a': 1},
        products: const {'b': 1},
        rate: 1,
        conditions: const [
          Condition(kind: 'minTemperature', value: 20),
          Condition(kind: 'maxTemperature', value: 30),
        ],
        effects: const [],
      );
      final engine = ReactionEngine([reaction]);
      final tooCold = Mixture(moles: {'a': 1}, temperature: 19);
      final atMinimum = Mixture(moles: {'a': 1}, temperature: 20);
      final inRange = Mixture(moles: {'a': 1}, temperature: 25);
      final atMaximum = Mixture(moles: {'a': 1}, temperature: 30);
      final tooHot = Mixture(moles: {'a': 1}, temperature: 31);

      expect(engine.step(tooCold, 1).nothingHappened, isTrue);
      expect(tooCold.amountOf('a'), 1);
      expect(engine.step(atMinimum, 1).nothingHappened, isFalse);
      expect(engine.step(inRange, 1).nothingHappened, isFalse);
      expect(engine.step(atMaximum, 1).nothingHappened, isFalse);
      expect(engine.step(tooHot, 1).nothingHappened, isTrue);
      expect(tooHot.amountOf('a'), 1);
    });

    test('reactions without conditions react when reactants are present', () {
      final mixture = Mixture(moles: {'a': 1});

      final result = ReactionEngine([_reaction(rate: 1, conditions: const [])])
          .step(mixture, 1);

      expect(result.nothingHappened, isFalse);
      expect(mixture.amountOf('a'), 0);
      expect(mixture.amountOf('b'), 1);
    });

    test(
      'rejects unsupported condition kinds when reactants are available',
      () {
        final engine = ReactionEngine([
          _reaction(conditionKind: 'pressure', conditionValue: 1),
        ]);

        expect(
          () => engine.step(Mixture(moles: {'a': 1}), 1),
          throwsUnsupportedError,
        );
      },
    );

    test(
      'rejects negative and non-finite time steps without changing mixture',
      () {
        for (final dt in [
          -1.0,
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ]) {
          final mixture = Mixture(moles: {'a': 1});

          expect(
            () => ReactionEngine([_reaction()]).step(mixture, dt),
            throwsArgumentError,
          );
          expect(mixture.moles, {'a': 1});
        }
      },
    );

    test('rejects negative and non-finite reaction rates', () {
      for (final rate in [
        -1.0,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          () => ReactionEngine([_reaction(rate: rate)]),
          throwsArgumentError,
        );
      }
    });

    test('rejects reactions without reactants', () {
      expect(
        () =>
            ReactionEngine([_reaction(id: 'empty', reactants: const {})])
                .step(Mixture(), 1),
        throwsStateError,
      );
    });

    test('rejects non-positive reactant coefficients', () {
      for (final coefficient in [0, -1]) {
        expect(
          () => ReactionEngine([
            _reaction(id: 'invalid_coefficient', reactants: {'a': coefficient}),
          ]).step(Mixture(moles: {'a': 1}), 1),
          throwsStateError,
        );
      }
    });
  });
}
