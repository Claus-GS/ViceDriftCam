-- The menu: opening and closing it, the camera row, sliders, presets and the reset.
local H = dofile("tests/support/world.lua")

local function drive(opts)
  local w = H.sim(opts)
  fake.pad_state = {lx = 0, ly = 0, rx = 0, ry = 0}
  w.step(3, 0)
  fake.enter(w.car)
  w.step(60, 0.6)
  return w
end

test("F12 opens and closes it, and nothing of it is drawn after", function()
  local w = drive()
  eq(#fake.draws, 0, "drawn while driving")
  fake.press("F12")
  w.step(5, 0.6)
  ok(#fake.draws > 0 and w.has("Camera"), "open")
  ok(w.st.hide ~= 0, "its buttons are kept from the game")
  fake.press("F12")
  w.step(20, 0.6)
  eq(#fake.draws, 0, "closed")
end)

test("R1 + D-pad right held half a second opens it, a short press doesn't", function()
  local w = drive()
  fake.pad_state.rb = true
  w.step(5, 0.6)
  fake.pad_state.right = true
  w.step(15, 0.6)
  eq(#fake.draws, 0, "after a quarter of a second")
  w.step(25, 0.6)
  ok(#fake.draws > 0, "open")
end)

test("every page opens, and opening them changes no setting", function()
  local w = drive()
  for _, way in ipairs({{"Drift camera settings >", "Fit to vehicle"},
                        {"Drift camera settings >", "Swing and look >", "Aim speed"},
                        {"In-car view settings >", "Following >"},
                        {"In-car view settings >", "Following >", "Steering speed %"},
                        {"In-car view settings >", "Head and position >", "Seat height"}}) do
    fake.press("F12")
    w.step(5, 0.6)
    for i = 1, #way - 1 do ok(w.click(way[i]), way[i]) end
    ok(w.has(way[#way]), way[#way] .. " is there")
    fake.press("F12")
    w.step(20, 0.6)
  end
  ok(not fake.noted("stopped after an error"), "no error")
  ok(not w.store():find('"menu"', 1, true), "nothing stored")
end)

test("the hold on D-pad up changes no camera while the menu is open", function()
  local w = drive()
  fake.press("F12")
  w.step(5, 0.6)
  ok(((H.word("state") or ""):find('"up":0', 1, true)), "the plugin isn't asked for it")
end)

test("Reset everything asks twice, then config.lua's values are back", function()
  local w = drive()
  fake.event("vicedriftcam:next", "{}")
  w.step(5, 0.6)
  ok(w.store():find('"camera":"inside"', 1, true), "changed")
  fake.press("F12")
  w.step(5, 0.6)
  ok(w.click("Reset everything"), "the button")
  ok(w.store():find('"camera":"inside"', 1, true), "asked once: nothing yet")
  ok(w.click("Sure? Reset everything"), "the second")
  w.step(60, 0.6)
  ok(w.camOn(), "the chase camera again")
end)

test("the pause button shuts the menu before the game's screen comes", function()
  local w = drive()
  fake.press("F12")
  w.step(5, 0.6)
  fake.pad_state.start = true
  w.step(2, 0.6)
  eq(#fake.draws, 0, "drawn")
end)

-- ---- the menu's own buttons and key --------------------------------------------------------------------------------

local function row(w, name)
  local t = w.text(function(d) return type(d.text) == "string" and d.text:sub(1, #name + 2) == name .. ": " end)
  return t and t.text or nil
end
local function choose(w, name)
  ok(w.click(assert(row(w, name), "no row " .. name)), name .. " pressed")
  ok(row(w, name):find("%(%d%)$"), name .. " waits")
end
local function hold(w, a, b, n)
  fake.pad_state[a] = true
  w.step(4, 0.6)
  fake.pad_state[b] = true
  w.step(n, 0.6)
  fake.pad_state[a], fake.pad_state[b] = nil, nil
  w.step(20, 0.6)
end

test("the menu's buttons are changed in the menu: L1 + D-pad left opens it from then on, R1 + right doesn't", function()
  local w = drive()
  fake.press("F12")
  w.step(5, 0.6)
  eq(row(w, "Menu buttons"), "Menu buttons: R1 + D-pad right", "as it comes")
  choose(w, "Menu buttons")
  ok(w.st.hide & (1 << 9 | 1 << 10) == (1 << 9 | 1 << 10), "L1 and R1 are kept from the game while it waits")
  hold(w, "lb", "left", 60)
  eq(row(w, "Menu buttons"), "Menu buttons: L1 + D-pad left", "taken, and the menu still open")
  ok(w.st.hide & (1 << 9 | 1 << 10) == 0, "the game has L1 and R1 back")
  fake.press("F12")
  w.step(20, 0.6)
  hold(w, "rb", "right", 60)
  eq(#fake.draws, 0, "the old pair")
  hold(w, "lb", "left", 60)
  ok(#fake.draws > 0, "the new pair opens it")
  fake.reload()
  fake.event("vicedriftcam:plugin", H.PLUGIN)
  w.step(60, 0.6)
  hold(w, "lb", "left", 60)
  ok(#fake.draws > 0, "after a reload too")
end)

test("a pair that can't be is refused with the reason, Circle doesn't leave, and after 8 s all is as it was", function()
  local w = drive()
  fake.press("F12")
  w.step(5, 0.6)
  choose(w, "Menu buttons")
  hold(w, "rb", "up", 5)
  ok(w.has("D-pad up changes the camera"), "D-pad up")
  hold(w, "left", "down", 5)
  ok(w.has("Two arrows can't be held together"), "two arrows")
  fake.pad_state.b = true
  w.step(5, 0.6)
  fake.pad_state.b = nil
  w.step(5, 0.6)
  ok(row(w, "Menu buttons"), "still open")
  w.step(60 * 9, 0.6)
  eq(row(w, "Menu buttons"), "Menu buttons: R1 + D-pad right", "as it was")
end)

test("the menu's key is changed in the menu; keys with other work are refused; Escape leaves it", function()
  local w = drive()
  local function key(k) fake.key(k, true) w.step(2, 0.6) fake.key(k, false) w.step(3, 0.6) end
  fake.press("F12")
  w.step(5, 0.6)
  choose(w, "Menu key")
  key("F7")
  ok(w.has("VODKA and Tequila use that key"), "F7")
  key("F11")
  ok(w.has("F11 changes the camera"), "F11")
  key("ESCAPE")
  eq(row(w, "Menu key"), "Menu key: F12", "left as it was, the menu open")
  choose(w, "Menu key")
  key("K")
  eq(row(w, "Menu key"), "Menu key: K", "taken")
  fake.press("K")
  w.step(20, 0.6)
  eq(#fake.draws, 0, "it closes the menu")
  ok(not pcall(fake.press, "F12") or #fake.draws == 0, "F12 is free")
  w.step(5, 0.6)
  eq(#fake.draws, 0, "F12 opens nothing")
  fake.press("K")
  w.step(5, 0.6)
  ok(w.click("Reset everything"))
  ok(w.click("Sure? Reset everything"))
  eq(row(w, "Menu key"), "Menu key: F12", "reset")
end)

test("the presets begin with Inertia, and the hood and the bumper have no preset", function()
  local w = drive()
  fake.press("F12")
  w.step(5, 0.6)
  ok(w.click("In-car view settings >"))
  ok(w.has("Inertia"), "Inertia as it comes") ok(w.has("Smoothing %"), "how softly the head moves")
  fake.reset()
  w = drive({config = H.with({neck_view = 2})})
  fake.press("F12")
  w.step(5, 0.6)
  ok(w.click("In-car view settings >"))
  ok(w.has("Hood view height") and not w.has("Following >") and not w.has("Smoothing %"), "only where it sits")
end)
