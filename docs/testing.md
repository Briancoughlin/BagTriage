# Testing

## Automated
| Command | Covers |
|---|---|
| `py -3.11 tests/run.py` | Item picking, safe deletion, when the popup shows, its buttons |
| `py -3.11 tests/test_safety.py` | The safety scan passes the addon and catches risky code |
| `py -3.11 tests/test_probe.py` | The in-game check reports and touches nothing |
| `py -3.11 tools/check_safety.py` | Scans the addon |

The game functions are faked, so these cannot show how the popup looks or how the game behaves.

## In game
- [x] In-game check (2027-01-01): all functions present, interface 16001
- [ ] No Lua errors at login
- [ ] With 1 free slot, the popup names a grey item and its value
- [ ] Delete removes that item and nothing else, with no "action blocked" message
- [ ] The popup hides in combat and returns after
- [ ] It can be dragged, and stays put after `/reload`
