local function agi(id, n, extra) return gear(id, "INVTYPE_HEAD", { AGILITY = n }, extra) end
local function offered() local up = NS.NextUpgrade(); return up and up.itemID end

local function start(...)
  bag(0, { size = 8, ... })
  NS.Snapshot()
end

test("offers nothing already owned at login", function()
  start(agi(1, 9))
  NS.Scan()
  eq(offered(), nil)
end)

test("offers newly looted gear", function()
  start()
  Game.bags[0][1] = agi(1, 9)
  NS.Scan()
  eq(offered(), 1)
end)

test("ignores items that only move", function()
  start(agi(1, 9))
  Game.worn[1] = agi(2, 1)
  NS.Snapshot()
  Game.bags[0][1], Game.bags[0][2] = nil, Game.bags[0][1]
  NS.Scan()
  Game.bags[0][3], Game.worn[1] = Game.worn[1], nil
  NS.Scan()
  eq(offered(), nil)
end)

test("does not see old gear as new after a level up", function()
  local function link(level) return "item:1::::::::" .. level .. ":1485:::::" end
  start(agi(1, 9, { link = link(30) }))
  Game.bags[0][1].link = link(31)
  NS.Scan()
  eq(offered(), nil)
end)

test("judges two random versions of one item separately", function()
  start()
  Game.bags[0][1] = agi(1, 9, { link = "item:1::::::5" })
  Game.worn[1] = agi(1, 5, { link = "item:1::::::6" })
  NS.Scan()
  eq(NS.NextUpgrade().link, "item:1::::::5")
end)

test("does nothing before the first snapshot", function()
  NS.ForgetSnapshot()
  bag(0, { agi(1, 9) })
  NS.Scan()
  eq(offered(), nil)
end)

test("keeps an item until its details load", function()
  start()
  Game.bags[0][1] = agi(1, 9, { uncached = true })
  NS.Scan()
  eq(offered(), nil)
  Game.bags[0][1].uncached = false
  eq(offered(), 1)
end)

test("keeps an item until the level allows it", function()
  start()
  Game.bags[0][1] = agi(1, 9, { minLevel = 31 })
  NS.Scan()
  eq(offered(), nil)
  Game.level = 31
  eq(offered(), 1)
end)

test("can be asked to check what is already in the bags", function()
  start(agi(1, 9))
  NS.QueueAll()
  eq(offered(), 1)
end)

test("drops a dismissed item", function()
  start(agi(1, 9))
  NS.QueueAll()
  NS.Drop("item:1")
  eq(offered(), nil)
end)
