# BagTriage

A World of Warcraft: Forever addon that keeps your bags tidy while you play. One
small popup offers to equip an upgrade, disenchant a spare piece of gear, or
delete your cheapest junk when space runs out.

[![check](https://github.com/Briancoughlin/BagTriage/actions/workflows/check.yml/badge.svg)](https://github.com/Briancoughlin/BagTriage/actions/workflows/check.yml)

## Why I built this
I can't code, but I understand code and I understand needs. I didn't want a long
clean-up every time I got back to town. I wanted the bags sorted out as I played,
with as little friction as possible, and without ever losing something I would
miss. I built it with Claude Code: I described what I needed, tried it in game
and asked for what was missing. [How it was built](docs/design.md#how-it-was-built).

## Features
- **Make room.** With one free slot or none, offers to delete your lowest-value grey item.
- **Equip.** Shows how much better a new item is and equips it in one click.
- **Disenchant.** For enchanters. Only gear that is no upgrade for any spec of your class.
- **Your weights.** Defaults for every spec, editable, with Pawn string import.
- **Respec preview.** See what in your bags would beat your gear as another spec.
- **Keep.** Marked items get a padlock in your bags and are listed with an Undo.
- **Sale warning.** Sell a kept item and you can buy it straight back.
- **Minimap button.** Click for the window, right-click to check your bags, drag to move.
- **Careful by design.** Nothing is deleted, disenchanted or equipped without your click.

## Install
1. Download `BagTriage-<version>.zip` from the
   [releases page](https://github.com/Briancoughlin/BagTriage/releases).
2. Unzip it and copy the `BagTriage` folder into `World of Warcraft\_forever_\Interface\AddOns`.
3. Close WoW completely and reopen it.

Interface version: 16001.

## Use
The popup appears by itself. It stays out of the way in combat.

| Command | What it does |
|---|---|
| `/bagtriage` | Brings back a popup you closed |
| `/bagtriage scan` | Looks through everything in your bags again (also **Scan bags** in the window) |
| `/bagtriage weights` | Your spec, stat weights, Pawn import and kept items |
| `/bagtriage role <name>` | Picks your spec without opening the window |

Pick your spec first: click it in the weights window and it stays highlighted.
Enchanters choose there which rarities are offered. Green is on to start with;
blue and purple are off, and warn you when turned on.

## Limitations
- Deleting and disenchanting cannot be undone. Read the item name before you click.
- The sale warning comes after the sale. Buy the item back before you log out.
- The game does not tell an addon your spec, so you pick it.
- Levels 1 to 59 use hand-set weights that are judgment calls. Level 60 values
  come from simulation and have not been tried in play.
- Hit and Crit are not scored yet.
- Whether the addon correctly skips gear your class cannot wear is unconfirmed.
- Gear with an effect the addon cannot read is never offered for disenchanting.
- The padlock shows on the default bags, not on other bag addons.

## Troubleshooting
| Problem | Try |
|---|---|
| Addon not listed | Restart WoW completely; check the folder is `AddOns\BagTriage` |
| No upgrade offered | Check your spec, then `/bagtriage scan` |
| No Disenchant offered | The item may be better for another spec, kept, or a rarity that is off |

## Credits
Healer weights: [SixtySim](https://sixtysim.com/data/). Damage weights were run
with [WoWSims Forever](https://github.com/wowsims/forever). See [docs/weights](docs/weights).

## Development
    py -3.11 -m pip install --target .deps -r tests/requirements.txt
    py -3.11 tools/check_safety.py
    py -3.11 tests/test_safety.py
    py -3.11 tests/test_probe.py
    py -3.11 tests/run.py

See [CONTRIBUTING.md](CONTRIBUTING.md), [docs/testing.md](docs/testing.md),
[docs/design.md](docs/design.md) (which includes how it was built) and [SECURITY.md](SECURITY.md).

## Licence
[MIT](LICENSE)
