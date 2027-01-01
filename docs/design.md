# BagTriage: design

A WoW Forever addon (interface 16001).

## Intent
Keep bags tidy during play, with as little friction as possible. A failure, even
if it technically works: an item destroyed or bound without the player meaning it.

## The popup
| Card | When | Rules |
|---|---|---|
| Make room | One free slot or none | Grey items only, lowest vendor value first |
| Upgrade | A new item scores higher than what is worn | Shows the difference; warns on Bind on Equip |
| Disenchant | An enchanter gets gear that is no use | Green by default; blue and purple only if turned on, with warnings |

Make room comes first, because full bags block looting.

## Safety rules
- One click per item; nothing happens in combat.
- A new card ignores clicks for half a second.
- Just before acting, the bag slot must still hold the item shown.
- Never delete anything above grey, quest items, Bind on Equip or equipment-set items.
- Keep an item for disenchanting if it is better for any spec of the class, or if
  the addon cannot judge it.

## Judging gear
Each item is scored with stat weights for the chosen spec. There are two bands:
levels 1 to 59 use [hand-set lists](weights/levelling-1-59.md), level 60 uses
[simulated values](weights/all-classes-2027-01-01.md). Pawn's own defaults are
not bundled, because its licence does not allow it.

## Decisions
- Disenchanting casts the spell and then targets the bag slot. A `/use` macro
  would have equipped the item if the cast failed.
- The player picks the spec. The game reports only the class, and talents can be
  mixed across trees.
- The sale warning uses the vendor's buyback list, since an addon cannot safely
  block a sale.

## Tested in game (1 January 2027)
On a level 6 druid, a level 30 hunter and a level 11 mage with Enchanting. The
checklist is in [testing.md](testing.md).

## How it was built
I can't code. I described what I needed, made the choices and tested it in the
game; Claude Code wrote the code and the tests. This is the short version.

| Step | What happened | The choice |
|---|---|---|
| Start with the need | I wrote a brief: one popup to equip, disenchant or make room | WoW Forever first |
| Find the defaults | Weights were scattered, and not every source allows reuse | Run a simulator ourselves, and use SixtySim for healers, with credit |
| Think about levelling | Level 60 numbers are wrong for a new character | Two bands, switched by level |
| Check before building | A throwaway addon reported what the game really offers | Build on what it showed, not on what other WoW versions do |
| Build in slices | Make room, then Equip, then Disenchant | Play each one before starting the next |
| Reduce friction | Typing a command to choose a spec was a chore | Click a spec, see it highlighted, and preview the others |
| Question the assumption | Reading talents would not name a spec in Forever | Drop detection and let the player choose |
| Make destroying safe | Disenchanting cannot be undone | Green only by default, warnings, and a Keep button |
| Use it, then fix it | Keeping something needed a way back | A Kept items tab with an Undo on each row |
| Catch what was missed | A second copy of an item was never offered | Fixed, with a test to hold it |
| Guard the kept things | It was not obvious which items were kept, or if I sold one | A padlock, a tooltip line and a buy-back warning |
