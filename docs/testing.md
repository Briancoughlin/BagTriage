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

## In game: Equip (user reports all passed, 2027-01-01, level 30 hunter)
- [ ] Inconclusive: no mail or plate was in the bags, so `CanUseItem` has not been seen to return false
- [x] Wearing Lambent Scale Cloak, `/bagtriage scan` offers Dark Leather Cloak at about +302%
- [x] One click equips it, with no "action blocked" message
- [x] A Bind on Equip offer has the yellow warning, and the game asks before binding
- [x] A newly looted upgrade appears by itself
- [x] Nothing shows in combat; no Lua errors

## In game: weights (user reports all working, 2027-01-01)
- [x] Spec check run: no usable spec reported, detection dropped
- [x] `/bagtriage weights` opens the window, and so does Options > AddOns > BagTriage
- [x] A changed weight survives `/reload` and changes what is offered
- [x] Reset to default works
- [x] A real Pawn string imports, with sensible names left out
- [x] Clicking a spec highlights it; Preview other specs lists sensible items

## In game: Disenchant (user reports all passed, 2027-01-01, level 11 mage)
Use a cheap green you do not want. Disenchanting cannot be undone.
- [x] `/btprobe` on the enchanter reports that it knows Disenchant
- [x] Clicking Disenchant while walking: nothing is equipped, used or lost
- [x] Standing still, it disenchants the shown item
- [x] With full bags, the materials can still be looted
- [x] `/bagtriage weights` shows Green, Blue and Purple; Blue and Purple warn
- [ ] Inconclusive: `CanUseItem` has still not been seen to return false (0 of 12 on the mage)

## In game: Kept items tab (user reports all working, 2027-01-01)
- [x] `/bagtriage weights` has Weights and Kept items tabs, laid out without overlap
- [x] Kept items lists what you pressed Keep on, with readable names
- [x] Undo on a row removes it and offers that item again

## In game: Keep marks and sale warning (user reports all working, 2027-01-01)
Use a kept item you would not mind losing: buying back is the only way to undo a sale.
- [x] A lock shows on every copy of a kept item in the bags, and goes after Undo
- [x] Its tooltip says "BagTriage: Keep"
- [x] Selling it shows the warning; Buy back returns it with no "action blocked" message
- [x] Selling something else shows nothing

## In game: minimap button, Scan bags and Keep (user reports all working, 2027-01-01)
- [x] A bag button shows on the minimap
- [x] Left-click opens the window and closes it again
- [x] Right-click checks the bags
- [x] Dragging moves it, and it stays there after `/reload`
- [x] Scan bags in the window brings up the next offer
- [x] Keep closes the card, with the window open
