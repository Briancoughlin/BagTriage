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
