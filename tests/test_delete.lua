local function offered()
  bag(0, { grey(101, 5, 3) })
  return NS.GetWorstDeletableItem()
end

test("deletes the offered item", function()
  local item = offered()
  eq(NS.DeleteItem(item), true)
  eq(Game.deleted[1], item.itemID)
  eq(#Game.deleted, 1)
end)

test("refuses when the slot changed", function()
  local item = offered()
  Game.bags[0][1].id = 999
  fails("changed", NS.DeleteItem(item))
  eq(#Game.deleted, 0)
end)

test("refuses when the stack grew", function()
  local item = offered()
  Game.bags[0][1].count = 20
  fails("changed", NS.DeleteItem(item))
  eq(#Game.deleted, 0)
end)

test("leaves a held cursor item alone", function()
  local item = offered()
  Game.cursor = 555
  fails("cursor", NS.DeleteItem(item))
  eq(Game.cursor, 555)
  eq(#Game.deleted, 0)
end)

test("refuses when the pickup gives something else", function()
  local item = offered()
  Game.pickupGives = 777
  fails("pickup", NS.DeleteItem(item))
  eq(#Game.deleted, 0)
  eq(Game.cursor, nil)
end)

test("refuses in combat", function()
  local item = offered()
  Game.combat = true
  fails("combat", NS.DeleteItem(item))
  eq(#Game.deleted, 0)
end)
