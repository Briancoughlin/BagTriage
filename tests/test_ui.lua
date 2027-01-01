local function button(text)
  for _, w in ipairs(Widgets) do
    if w.kind == "Button" and w.text == text then return w end
  end
end

local function popup()
  for _, w in ipairs(Widgets) do
    if w.name == "BagTriageFrame" then return w end
  end
end

test("formats money", function()
  eq(NS.FormatMoney(10203), "1g 2s 3c")
  eq(NS.FormatMoney(15), "15c")
  eq(NS.FormatMoney(0), "0c")
end)

test("delete button deletes the shown item once", function()
  bag(0, { size = 2, grey(101, 5, 3) })
  NS.Refresh()
  eq(popup():IsShown(), true)
  Game.now = Game.now + 1
  button("Delete").scripts.OnClick()
  eq(#Game.deleted, 1)
  eq(Game.deleted[1], 101)
end)

test("a refused delete shows the current item instead", function()
  bag(0, { size = 1, grey(101) })
  NS.Refresh()
  Game.bags[0][1] = grey(202)
  Game.now = Game.now + 1
  button("Delete").scripts.OnClick()
  eq(#Game.deleted, 0)
  Game.now = Game.now + 1
  button("Delete").scripts.OnClick()
  eq(Game.deleted[1], 202)
end)

test("dragging saves the position", function()
  popup().scripts.OnDragStop(popup())
  eq(BagTriageDB.point[1], "TOP")
  eq(BagTriageDB.point[3], -20)
end)

test("close button keeps it closed until the slash command", function()
  bag(0, { size = 2, grey(101) })
  NS.Refresh()
  button("Close").scripts.OnClick()
  NS.Refresh()
  eq(popup():IsShown(), false)
  SlashCmdList.BAGTRIAGE("")
  eq(popup():IsShown(), true)
end)

test("a quick second click does not delete the next item", function()
  bag(0, { size = 2, grey(101), grey(102, 1, 5) })
  NS.Refresh()
  Game.now = Game.now + 1
  button("Delete").scripts.OnClick()
  Game.bags[0][1] = nil -- the game removes the deleted stack
  NS.Refresh()
  button("Delete").scripts.OnClick()
  eq(#Game.deleted, 1)
  Game.now = Game.now + 1
  button("Delete").scripts.OnClick()
  eq(Game.deleted[2], 102)
end)

local function equipButton()
  for _, w in ipairs(Widgets) do
    if w.name == "BagTriageEquip" then return w end
  end
end

local function offerCloak(extra)
  NS.HidePopup()
  bag(0, { size = 8, gear(1, "INVTYPE_CLOAK", { AGILITY = 3, armor = 18 }, extra) })
  Game.worn[15] = gear(2, "INVTYPE_CLOAK", { SPIRIT = 2, armor = 19 })
  NS.ForgetSnapshot()
  NS.QueueAll()
  NS.Refresh()
end

local function click()
  local equip = equipButton()
  equip.scripts.PreClick(equip)
  return equip.attributes.macrotext
end

test("equip button names the slot and the bag slot", function()
  offerCloak()
  Game.now = Game.now + 1
  eq(click(), "/equipslot 15 0 1")
  eq(equipButton().attributes.type, "macro")
  eq(equipButton().attributes.useOnKeyDown, false)
end)

test("equip does nothing when clicked at once", function()
  offerCloak()
  eq(click(), "")
end)

test("equip does nothing after the slot changes", function()
  offerCloak()
  Game.now = Game.now + 1
  Game.bags[0][1] = gear(3, "INVTYPE_CLOAK", {})
  eq(click(), "")
end)

test("shows only the button for the mode", function()
  offerCloak()
  eq(equipButton():IsShown(), true)
  eq(button("Delete"):IsShown(), false)
  NS.ForgetSnapshot()
  bag(0, { size = 2, grey(101) })
  NS.Refresh()
  eq(equipButton():IsShown(), false)
  eq(button("Delete"):IsShown(), true)
end)

test("close drops the offered item", function()
  offerCloak()
  button("Close").scripts.OnClick()
  eq(popup():IsShown(), false)
  eq(NS.NextOffer(), nil)
end)

test("stores a role only if the class allows it", function()
  Game.class = "DRUID"
  SlashCmdList.BAGTRIAGE("role bear")
  eq(BagTriageCharDB.role, "bear")
  Game.class = "HUNTER"
  SlashCmdList.BAGTRIAGE("role bear")
  eq(NS.Role(), "beastmastery")
end)

test("scan offers gear already in the bags", function()
  NS.ForgetSnapshot()
  bag(0, { size = 8, gear(1, "INVTYPE_HEAD", { AGILITY = 3 }) })
  SlashCmdList.BAGTRIAGE("scan")
  eq(popup():IsShown(), true)
  eq(equipButton():IsShown(), true)
end)

test("a popup that reappears starts the click pause again", function()
  offerCloak()
  Game.now = Game.now + 1
  NS.HidePopup()
  NS.Refresh()
  eq(click(), "")
end)

test("changing role checks the bags again", function()
  NS.HidePopup()
  NS.ForgetSnapshot()
  Game.class = "DRUID"
  bag(0, { size = 8, gear(1, "INVTYPE_CHEST", { SPELL_POWER = 5 }) })
  SlashCmdList.BAGTRIAGE("role balance")
  eq(popup():IsShown(), true)
end)

local function byName(name)
  for _, w in ipairs(Widgets) do
    if w.name == name then return w end
  end
end

local function offerShard(extra)
  NS.HidePopup()
  NS.ForgetSnapshot()
  Game.enchanter = true
  Game.worn[1] = gear(99, "INVTYPE_HEAD", { AGILITY = 10 })
  bag(0, { size = 8, gear(1, "INVTYPE_HEAD", { AGILITY = 2 }, extra) })
  NS.QueueAll()
  NS.Refresh()
end

local function cast()
  local b = byName("BagTriageDisenchant")
  b.scripts.PreClick(b)
  return b.attributes.spell, b.attributes["target-bag"], b.attributes["target-slot"]
end

local function noted(part)
  for _, w in ipairs(Widgets) do
    if w.kind == "FontString" and w.text and w.text:find(part, 1, true) then return true end
  end
  return false
end

test("disenchant button casts on the shown slot", function()
  offerShard()
  Game.now = Game.now + 1
  local spell, b, slot = cast()
  eq(spell, "Disenchant")
  eq(b, 0)
  eq(slot, 1)
  eq(byName("BagTriageDisenchant").attributes.type, "spell")
  eq(byName("BagTriageDisenchant"):IsShown(), true)
  eq(button("Delete"):IsShown(), false)
end)

test("disenchant does nothing when clicked at once or after the slot changes", function()
  offerShard()
  eq(cast(), nil)
  Game.now = Game.now + 1
  Game.bags[0][1] = gear(3, "INVTYPE_HEAD", {})
  local spell, b, slot = cast()
  eq(spell, nil)
  eq(b, nil)
  eq(slot, nil)
end)

test("Keep closes the card and remembers", function()
  offerShard()
  button("Keep").scripts.OnClick()
  eq(popup():IsShown(), false)
  eq(BagTriageCharDB.keep["item:1"], true)
end)

test("warns on blue and purple offers, not on green", function()
  BagTriageCharDB = { disenchant = { [2] = true, [3] = true, [4] = true } }
  offerShard()
  eq(noted("Rare item"), false)
  offerShard({ quality = 3 })
  eq(noted("Rare item: disenchanting destroys it"), true)
  offerShard({ quality = 4, bind = 2 })
  eq(noted("Epic item: disenchanting destroys it"), true)
  eq(noted("Could be sold instead"), true)
end)

test("equipping marks the worn item as replaced", function()
  NS.HidePopup()
  NS.ForgetSnapshot()
  Game.enchanter = true
  NS.Snapshot()
  Game.worn[15] = gear(2, "INVTYPE_CLOAK", { SPIRIT = 2 })
  bag(0, { size = 8, gear(1, "INVTYPE_CLOAK", { AGILITY = 3 }) })
  NS.Snapshot()
  NS.QueueAll()
  NS.Refresh()
  Game.now = Game.now + 1
  local equip = byName("BagTriageEquip")
  equip.scripts.PreClick(equip)
  equip.scripts.PostClick(equip)
  Game.bags[0][1], Game.worn[15] = Game.worn[15], Game.bags[0][1]
  NS.OnEvent("BAG_UPDATE_DELAYED")
  eq(byName("BagTriageDisenchant"):IsShown(), true)
end)
