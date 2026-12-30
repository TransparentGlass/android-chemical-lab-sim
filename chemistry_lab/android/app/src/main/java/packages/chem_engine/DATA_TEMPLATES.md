# Data Templates Guide

How to add chemistry data to the Virtual Chemistry Lab. All templates live in
`packages/chem_engine/lib/assets/data/templates/`.

| Template | What it describes | Dart model |
|---|---|---|
| `species_template.json` | A chemical substance | `Species` |
| `reaction_template.json` | One complete reaction | `Reaction` |
| `condition_template.json` | A requirement for something to happen | `Condition` |
| `effect_template.json` | A visual or physical result of a reaction | `Effect` |
| `mixture_template.json` | The contents of a beaker | `Mixture` |

---

## 1. Species

Defines a chemical substance. **Add species first**, because reactions and mixtures refer to species IDs.

| Field | Required | Description |
|---|---|---|
| `id` | yes | Unique lowercase identifier, used everywhere else (e.g. `nahco3`) |
| `name` | yes | Human-readable name (e.g. `Baking soda`) |
| `formula` | yes | Chemical formula (e.g. `NaHCO3`) |
| `atoms` | yes | Element symbol mapped to atom count (e.g. `{ "Na": 1, "H": 1, "C": 1, "O": 3 }`) |
| `molarMass` | yes | Grams per mole (number) |
| `state` | yes | One of `solid`, `liquid`, `gas`, `aqueous` |
| `color` | no | Display color, preferably hex (e.g. `#FFFFFF`) |

```json
{
  "id": "nahco3",
  "name": "Baking soda",
  "formula": "NaHCO3",
  "atoms": { "Na": 1, "H": 1, "C": 1, "O": 3 },
  "molarMass": 84.01,
  "state": "solid",
  "color": "#FFFFFF"
}
```

---

## 2. Reaction

Defines one complete chemical reaction.

| Field | Required | Description |
|---|---|---|
| `id` | yes | Unique reaction identifier (e.g. `bicarb_vinegar`) |
| `type` | no | Teaching or category label (e.g. `double_replacement`). The engine ignores it |
| `reactants` | yes | Species IDs mapped to coefficients |
| `products` | yes | Species IDs mapped to coefficients |
| `rate` | yes | Fraction of the available reaction extent consumed per second |
| `conditions` | yes | List of required conditions. An empty array `[]` means it reacts on contact |
| `effects` | yes | List of visual or physical effects the reaction produces |

```json
{
  "id": "bicarb_vinegar",
  "type": "double_replacement",
  "reactants": { "nahco3": 1, "ch3cooh": 1 },
  "products": { "ch3coona": 1, "h2o": 1, "co2": 1 },
  "rate": 0.5,
  "conditions": [],
  "effects": [
    { "kind": "gas", "species": "co2" },
    { "kind": "temperature", "delta": -2 }
  ]
}
```

**Important:** the reaction's condition format uses `kind` and `value`. This is different from the generic `Condition` model in section 3, which stores custom parameter fields.

---

## 3. Condition

A requirement that must be met, handled by the general `Condition` model in `models/condition.dart`.

| Field | Description |
|---|---|
| `kind` | Condition type, such as `temperature`, `pressure`, or `state` |
| *(everything else)* | Parameters for that condition. Their names are stored in `params` |

The Dart parser automatically removes `kind` and places the remaining values inside `params`.

```json
{ "kind": "temperature", "min": 100 }
```

parses to `kind = "temperature"` and `params = { "min": 100 }`.

Inside a reaction's `conditions` list, use the reaction format instead:

```json
{ "kind": "minTemperature", "value": 100 }
```

Reaction conditions currently support `minTemperature` and `maxTemperature`,
both compared against the mixture's temperature in degrees Celsius.

---

## 4. Effect

Describes a visual or physical result of a reaction. The engine only reports effects; the game layer draws them.

| Field | Required | Description |
|---|---|---|
| `kind` | yes | Effect type, such as `gas`, `precipitate`, `colorChange`, or `temperature` |
| `species` | yes | The affected species ID. Use `null` when no species is involved |
| `delta` | no | Numerical change, such as a temperature change in degrees C |

```json
{ "kind": "gas", "species": "co2" }
{ "kind": "temperature", "species": null, "delta": -2 }
```

---

## 5. Mixture

The contents of a beaker or reaction vessel.

| Field | Required | Description |
|---|---|---|
| `moles` | yes | Species IDs mapped to quantities in moles |
| `temperature` | yes | Mixture temperature in degrees Celsius |

Every key in `moles` must match a species `id`.

```json
{
  "moles": { "h2o": 53.0, "ch3cooh": 0.83 },
  "temperature": 25
}
```

---

## How to add data

1. **Copy** the appropriate template.
2. **Replace** all placeholder values.
3. **Remove** fields that do not apply, except required fields.
4. **Add species first**, because reactions and mixtures refer to species IDs.
5. **Store each model in a JSON array** in its own file:
   - `species.json`: array of species
   - `reactions.json`: array of reactions
   - `presets.json`: array of mixtures/presets

   ```json
   [
     { "id": "hcl", "name": "Hydrochloric acid", "...": "..." },
     { "id": "naoh", "name": "Sodium hydroxide", "...": "..." }
   ]
   ```

### Rules to remember

- Keep IDs **lowercase** and consistent everywhere they appear.
- Use **numbers** (not strings) for masses, mole quantities, coefficients, and rates.
- Do **not** use `null` for fields the Dart model marks as required.
- Make sure every reaction is **balanced**: atom counts must match on both sides.
