# Level 60 stat weights, all classes (2027-01-01)

First-pass values, **not final defaults**. Druid Balance, Cat and Bear are in [druid-2027-01-01.md](druid-2027-01-01.md).

- **Damage and tank specs:** [WoWSims Forever](https://github.com/wowsims/forever) v1.0.183 (MIT), build 1.60.1.71619, run locally, one run each, with the named preset or the build's default.
- **Healers:** [SixtySim](https://sixtysim.com/data/) ("Free to use with credit: SixtySim (sixtysim.com)"), engine 7a44762, build 1.60.1.71542, Phase 1, 1 boss 3 min, updated 25 Dec 2026. Not run by us.

Each value compares one point (or 1%) with one point of the reference stat. "±" is the simulator's error. Stats that came out as zero are left out.

## Casters (reference: Spell Damage = 1)

| Stat | Mage Arcane | Mage Fire | Mage Frost (Frost Med) | Warlock Affliction | Warlock Demonology (Shadow Brand) | Warlock Destruction | Shadow Priest | Elemental Shaman |
|---|---|---|---|---|---|---|---|---|
| Intellect | 1.05 | 0.66 | 0.20 | 0.32 | 0.44 | 0.42 | 0.26 | 0.24 |
| Spirit | 0.32 | 0.35 | 0.06 | 0.01 | 0.21 | 0.09 | 0 | 0.05 |
| School damage | Arcane 0.89, Fire 0.11 | Fire 0.88, Arcane 0.12 | Frost 1.00 | Shadow 1.00 | Shadow 0.91, Fire 0.09 | Fire 0.68, Shadow 0.32 | Shadow 1.00 | Nature 0.90, Fire 0.10 |
| Spell Piercing | 2.87 | 2.66 | 2.14 | 0.44 | 1.39 | 1.50 | 2.53 | 2.10 |
| 1% Hit | 0 | 2.10 ±0.99 | 0.09 ±0.59 | 7.00 | 14.06 | 0.67 ±0.73 | 7.26 | 2.41 |
| 1% Crit | 12.93 | 12.54 | 9.66 | 10.73 | 13.75 | 10.64 | 13.44 | 9.83 |
| 1% Haste | 13.26 | 9.18 | 12.63 | 3.19 | 10.65 | 8.58 | -0.89 ±0.79 | 11.93 |
| MP5 | 0.22 | 0.69 | 0.06 | 0.27 | 0.46 | 0.39 | 0 | 0.17 |

## Rogue (reference: Attack Power = 1, pre-raid presets)

| Stat | Assassination (Mutilate) | Combat (Sinister Strike) | Subtlety |
|---|---|---|---|
| Strength | 1.10 | 1.10 | 1.10 |
| Agility | 1.95 | 1.86 | 1.89 |
| 1% Hit | 18.78 | 16.66 | 11.45 |
| 1% Crit | 25.40 | 21.38 | 22.15 |
| 1% Haste | 14.44 | 13.61 | 9.01 |
| 1% Expertise | 25.68 | 21.51 | 16.74 |
| Armor Penetration | 0.41 | 0.37 | 0.23 |
| Spell Piercing | 0.72 | 0.27 | 0.18 |
| Bonus Weapon Damage | 9.71 | 8.28 | 5.07 |
| Main Hand DPS | 7.39 | 9.57 | 8.72 |
| Off Hand DPS | 2.81 | 3.42 | 1.46 |

## Hunter (reference: Agility = 1)

| Stat | Marksmanship | Beast Mastery | Survival |
|---|---|---|---|
| Intellect | 0.52 | 0.41 | 0.48 |
| Spirit | 0.08 | 0.02 | 0.08 |
| Ranged Attack Power | 0.33 | 0.33 | 0.31 |
| 1% Hit | 0.27 | 0.29 | 0.27 |
| 1% Crit | 12.89 | 13.22 | 9.89 |
| 1% Ranged Crit | 11.93 | 10.86 | 9.78 |
| 1% Haste | 8.38 | 9.35 | 6.87 |
| 1% Expertise | 2.42 | 4.51 | 0 |
| Armor Penetration | 0.12 | 0.11 | 0.11 |
| MP5 | 0.23 | 0.07 | 0.22 |
| Bonus Weapon Damage | 0.99 | 0.92 | 0.94 |
| Ranged DPS | 2.59 | 2.58 | 2.53 |

## Melee with other reference stats

| Stat | Warrior Fury (ref Strength) | Warrior Arms (ref Strength) | Paladin Retribution (ref AP) | Shaman Enhancement (ref AP) |
|---|---|---|---|---|
| Strength | 1.00 | 1.00 | 2.40 | 2.20 |
| Agility | 0.66 | 0.81 | 1.80 | 1.60 |
| Intellect | | | 1.09 | 2.25 |
| Attack Power | 0.45 | 0.45 | 1.00 | 1.00 |
| Spell Damage | | | 1.44 | 1.41 |
| School damage | | | Holy 1.44 | Nature 0.93, Fire 0.48 |
| Spell Piercing | | | 0.18 | 3.50 |
| 1% Hit | 8.92 | 0.36 | 5.63 | 0 |
| 1% Crit | 12.89 | 14.95 | 33.88 | 42.88 |
| 1% Haste | 7.87 | 6.36 | 18.35 | 26.35 |
| 1% Expertise | 12.09 | 8.32 | 0 | 54.18 |
| Armor Penetration | 0.19 | 0.22 | 0.25 | 0.44 |
| Main Hand DPS | 4.84 | 7.57 | 14.21 | 14.26 |
| Off Hand DPS | 1.63 | | | |

## Tanks

Damage uses Strength = 1. Damage taken and TMI (how spiky it is) use a survival stat = 1, so the two groups cannot be compared directly. For damage taken, higher means more useful.

| Stat | Prot Warrior damage | Taken (ref Stamina) | TMI | Prot Paladin damage | Taken (ref Armor) | TMI |
|---|---|---|---|---|---|---|
| Strength | 1.00 | -0.07 ±0.69 | 0.01 | 1.00 | 0.85 | 0.05 |
| Agility | 0.57 | -15.02 ±2.83 | 0.24 ±0.43 | 0.45 | 21.51 | 13.88 ±7.87 |
| Stamina | 0.03 | 1.00 ±2.36 | 1.00 | 0.01 | 0.21 | 69.90 |
| Attack Power | 0.44 | 0 | 0 | 0.45 | 0 | 0 |
| Spell / Holy Damage | | | | 1.44 | 2.27 | 0.78 |
| 1% Hit | 10.17 | -14.74 ±26.68 | -0.89 ±3.21 | 8.87 | -0.28 ±11.61 | 1.72 ±59.53 |
| 1% Crit | 12.32 | 24.54 ±26.93 | -1.85 ±4.31 | 19.71 | 13.01 | 2.16 ±18.09 |
| 1% Haste | 6.81 | 13.97 ±26.07 | -1.83 ±3.46 | 11.91 | 21.82 | 34.90 ±88.88 |
| 1% Expertise | 12.95 | -110.36 ±27.23 | 0.61 ±3.69 | 16.96 | 79.44 | 56.91 ±87.72 |
| Defense | -0.39 | -32.29 | 0.55 ±0.42 | -0.12 | 45.69 | 22.00 |
| 1% Block | 0.16 | -13.84 | 0.95 ±2.27 | 4.93 | 109.54 | 74.25 ±45.34 |
| Block Value | 0.63 | -6.84 | 0.22 | -0.33 | 19.24 | 20.97 |
| 1% Dodge | -1.33 | -228.57 | 1.54 ±5.10 | -3.10 | 328.81 | 124.61 ±92.53 |
| 1% Parry | 1.43 | -231.18 | 3.70 ±4.75 | 0.51 | 345.89 | 105.26 ±114.66 |
| Armor | 0 | -1.17 | 0.06 | 0 | 1.00 | 1.00 |
| Main Hand DPS | 3.68 | 0 | 0 | 6.17 | 0 | 0 |

The Warrior's "damage taken" column has the opposite sign to the Paladin's and Bear's. Its Stamina reference has an error larger than itself, so do not use that column until it is rerun against another reference.

## Healers (SixtySim, reference: Healing Power = 1)

| Stat | Resto Druid | Holy Paladin | Holy Priest | Disc Priest | Resto Shaman |
|---|---|---|---|---|---|
| MP5 | 1.71 | 2.37 | 2.39 | 2.51 | 2.21 |
| Intellect | 1.43 | 1.95 | 1.76 | 1.63 | 1.93 |
| Spirit | 1.11 | 0.56 | 1.40 | 0.89 | 0.74 |
| 1% Crit | 9.78 | 29.2 | 12.3 | 14.8 | 13.0 |
| 1% Haste | 5.87 | 10.6 | 7.61 | 7.19 | 4.02 |

Holy Paladin, Disc Priest and Resto Shaman pages were marked "updating", so recheck those.

## Before using as defaults

- **Near-zero Hit or Expertise** usually means the preset gear already has enough. A character with less gear values it much more.
- **Noise:** repeat runs moved 1% stats by about 1 point. Use more iterations.
- **Odd values to check:** Shadow Priest Haste below zero, the large Spell Piercing figures, Enhancement Expertise.
- **Healers** rest on one source that we have not run ourselves.
