# Testing

## Automated
| Command | Covers |
|---|---|
| `py -3.11 tests/run.py` | Item picking, safe deletion, when the popup shows, its buttons |
| `py -3.11 tests/test_safety.py` | The safety scan passes the addon and catches risky code |
| `py -3.11 tests/test_probe.py` | The in-game check reports and touches nothing |
| `py -3.11 tools/check_safety.py` | Scans the addon |

The game functions are faked, so these cannot show how the popup looks or how the game behaves.

## In game (all passed 2027-01-01, on a druid)
- [x] In-game check (2027-01-01): all functions present, interface 16001
- [x] No Lua errors at login
- [x] With 1 free slot, the popup names a grey item and its value
- [x] Delete removes that item and nothing else, with no "action blocked" message
- [x] The popup hides in combat and returns after
- [x] It can be dragged, and stays put after `/reload`

## In game: Equip (not yet run)
- [ ] `/btprobe` on the hunter marks an unwearable piece `usable = false`
- [ ] Wearing Lambent Scale Cloak, `/bagtriage scan` offers Dark Leather Cloak at about +302%
- [ ] One click equips it, with no "action blocked" message
- [ ] A Bind on Equip offer has the yellow warning, and the game asks before binding
- [ ] A newly looted upgrade appears by itself
- [ ] Nothing shows in combat; no Lua errors
