test("picks the cheapest grey stack", function()
  bag(0, { grey(101, 5, 3), grey(102, 1, 10) })
  eq(NS.GetWorstDeletableItem().itemID, 102) -- 10 copper beats 15
end)

test("never offers protected items", function()
  bag(0, { white(1), grey(6948), grey(2, 1, 1, { quest = true }), grey(3, 1, 1, { class = 12 }),
           grey(4, 1, 1, { bind = 2 }), grey(5, 1, 1, { inSet = true }), grey(6, 1, 1, { locked = true }) })
  eq(NS.GetWorstDeletableItem(), nil)
end)

test("skips an item whose details have not loaded", function()
  bag(0, { grey(101, 1, 1, { uncached = true }), grey(102, 1, 50) })
  eq(NS.GetWorstDeletableItem().itemID, 102)
end)

test("ignores free slots in special bags", function()
  bag(0, { size = 4, grey(1), grey(2), grey(3) })
  bag(1, { size = 16, family = 1 })
  eq(NS.FreeSlots(), 1)
end)

test("never offers quest starters or quest-bound items", function()
  bag(0, { grey(1, 1, 1, { questID = 55 }), grey(2, 1, 1, { bind = 4 }) })
  eq(NS.GetWorstDeletableItem(), nil)
end)
