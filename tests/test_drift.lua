-- The drift camera's word to the plugin: the vehicle's size, walls, the right stick and a weapon; and smooth switching.
local H = dofile("tests/support/world.lua")
local BOX, HEIGHT = "ENTITY::VI_GET_ENTITY_BOUNDING_BOX", "ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND"

-- The last word of that name that says KEY, as a table of its numbers
local function word(name, key)
  for i = #fake.emitted, 1, -1 do
    local e = fake.emitted[i]
    if e.name == "vicedriftcam:" .. name and e.json:find('"' .. key .. '":', 1, true) then
      local v = {}
      for k, n in e.json:gmatch('"(%w+)":(%-?[%d%.]+e?[%+%-]?%d*)') do v[k] = tonumber(n) end
      return v
    end
  end
  return {}
end
local function near(a, b, s) ok(a and math.abs(a - b) < 0.01, s .. ": " .. tostring(a) .. ", not " .. b) end

-- BOX: {width, length, metres from its middle to its back, lowest, highest}; RIDE: its middle over the road
local function drive(changes, box, ride, opts)
  fake.reset()
  opts = opts or {}
  opts.config = H.with(changes or {})
  local w = H.sim(opts)
  local gun = {held = 0xAAAA, shooting = false}
  fake.natives["WEAPON::_GET_DEFAULT_UNARMED_WEAPON_HASH"] = function() return 0xAAAA end
  fake.natives["WEAPON::_GET_PED_CURRENT_HELD_WEAPON"] = function() return gun.held end
  fake.natives["PED::IS_PED_SHOOTING"] = function() return gun.shooting end
  if box then
    fake.natives[HEIGHT] = function() return ride end
    fake.natives[BOX] = function(_, a, b)
      a:set_f32(0, -box[1] / 2) a:set_f32(4, -box[3]) a:set_f32(8, box[4])
      b:set_f32(0, box[1] / 2) b:set_f32(4, box[2] - box[3]) b:set_f32(8, box[5])
    end
  end
  fake.pad_state = {lx = 0, ly = 0, rx = 0, ry = 0}
  w.step(3, 0)
  fake.enter(w.car)
  w.step(120, 0.6)
  return w, gun
end

local TRUCK = {2.6, 8.5, 4.4, -1.3, 2.3}

test("on a truck the camera sits further back and higher, and on a usual car as set", function()
  drive({cam_distance = 5, cam_height = 1.9}, {1.9, 4.6, 2.3, -0.45, 0.9}, 0.5)
  local car = word("chase", "dist")
  near(car.dist, 5, "a car's distance")
  drive({cam_distance = 5, cam_height = 1.9}, TRUCK, 1.4)
  local truck = word("chase", "dist")
  ok(truck.dist > 7, "further back: " .. truck.dist)
  ok(truck.height + 1.4 > car.height + 0.5 + 0.8, "higher over the road: " .. truck.height)
  near(truck.top, 2.3, "its top is said")
  drive({cam_distance = 5, cam_height = 1.9, cam_fit = false}, TRUCK, 1.4)
  near(word("chase", "dist").dist, 5, "switched off: as set")
end)

test("walls are kept out of, unless it is switched off; a bike's top is its rider's head", function()
  drive()
  eq(word("chase", "walls").walls, 1, "on as it comes")
  eq(word("chase", "walls").top, 0, "a car of no known size: the plugin's own guess")
  drive({cam_walls = false})
  eq(word("chase", "walls").walls, 0, "off")
  drive({}, nil, nil, {bike = true, name = "bati"})
  eq(word("chase", "walls").top, 1.05, "a rider's head")
end)

test("the right stick turns the view all round; R3 looks behind meanwhile; an arrow held: the game's", function()
  local w = drive()
  eq(word("chase", "orb").orb, 1, "looking round")
  fake.pad_state.rx, fake.pad_state.ry = 1, -0.7
  w.step(3, 0.6)
  local m = word("chase", "orb")
  eq(m.sx, 1) eq(m.sy, -0.7) eq(m.look, 0, "no quarter turn")
  fake.pad_state.rs = true
  w.step(3, 0.6)
  m = word("chase", "orb")
  near(math.abs(m.look), math.pi, "behind") eq(m.orb, 0) eq(m.sx, 0)
  fake.pad_state.rs = nil
  fake.pad_state.down = true
  w.step(5, 0.6)
  eq(word("chase", "orb").sx, 0, "an arrow: the game's stick")
end)

test("the look behind takes as long as Smooth switching says, softly, and the way back sets off at once", function()
  for _, c in ipairs({{0, 0.5, 0.5}, {0.2, 0.5, 0.5}, {0.45, 0.7875, 0.669}, {0.55, 0.9625, 0.818},
    {1.5, 1.6, 1.36}}) do
    local w = drive({cam_smooth = c[1]})
    fake.pad_state.rs = true
    w.step(2, 0.6)
    near(math.abs(word("chase", "look").look), math.pi, "behind")
    near(word("chase", "looks").looks, c[2], c[1] .. ": there") eq(word("chase", "soft").soft, 1, "softly")
    w.step(40, 0.6)
    fake.pad_state.rs = nil
    w.step(1, 0.6)
    eq(word("chase", "look").look, 0, "ahead from the first frame on")
    near(word("chase", "looks").looks, c[3], c[1] .. ": back") eq(word("chase", "soft").soft, 1, "softly")
  end
end)

-- R3 is clicked with the thumb that has the stick. HOW: where the stick is, by the seconds since R3 was let go of; FOR:
-- this long. When does the plugin hear of a push?
local function click(w, x, y)
  fake.pad_state.rx, fake.pad_state.ry, fake.pad_state.rs = x, y, true
  w.step(30, 0.6)
  fake.pad_state.rs = nil
end
local function pushes(w, how, secs)
  local t0, at = fake.now, nil
  while fake.now - t0 < secs * 1000 do
    fake.pad_state.rx, fake.pad_state.ry = how((fake.now - t0) / 1000)
    w.step(1, 0.6)
    local m = word("chase", "orb")
    eq(m.look, 0, "the way back from the first frame on") eq(m.orb, 1, "looking round")
    if m.sx ~= 0 or m.sy ~= 0 then at = at or (fake.now - t0) / 1000 end
  end
  return at
end

test("a thumb still on the stick as R3 is let go of is no look: the view goes all the way back", function()
  for _, T in ipairs({
    {"lies on it", 0.09, 0, function(t) return 0.1 + 0.06 * math.sin(9 * t), 0.03 end},
    {"slips off it", 0.08, 0.02, function(t) return t < 0.06 and 0.08 or t < 0.22 and 0.45 or 0, 0 end},
    {"flicks it to its end", 0.06, 0, function(t) return 0, t > 0.05 and t < 0.25 and -1 or 0 end},
    {"lets it spring back", 0.9, -0.2, function(t) return 0.9 * math.max(0, 1 - 12 * t), 0 end},
    {"taps at it", 0, 0, function(t) return t < 0.6 and t % 0.16 < 0.09 and 0.7 or 0, 0 end},
    {"leans on it all the way", 0.3, 0.2, function() return 0.3, 0.2 end, 0.8},
  }) do
    local w = drive()
    click(w, T[2], T[3])
    local at = pushes(w, T[4], T[5] or 2.5)
    if at then error("a thumb that " .. T[1] .. ": a look " .. at .. " s after he let go") end
  end
  -- (let go of under the game's pause: the way back is counted from there)
  local w = drive()
  fake.pad_state.rs = true
  w.step(30, 0.6)
  fake.now = fake.now + 150000
  fake.pad_state.rs, fake.pad_state.rx = nil, 0.36
  eq(pushes(w, function(t) return t < 0.2 and 0.4 or 0, 0 end, 1.5), nil, "after a pause")
end)

test("pushed well over for a moment the stick is his on the way back too, and once the view is ahead as ever",
function()
  for _, T in ipairs({{"from rest", 0, 0.1}, {"over all along", 1, 0}, {"the other way", -0.5, 0.05}}) do
    local w = drive()
    click(w, T[2], 0)
    local at = pushes(w, function(t) return t >= T[3] and 0.8 or T[2], 0 end, 0.7)
    ok(at and at - T[3] > 0.2 and at - T[3] < 0.32, T[1] .. ": his after a quarter of a second: " .. tostring(at))
    click(w, 0.8, 0)  -- (behind again, with the stick still where it was)
    at = pushes(w, function() return 0.8, 0 end, 0.7)
    ok(at and at > 0.2 and at < 0.32, T[1] .. ", once more: " .. tostring(at))
  end
  local w = drive()
  click(w, 0, 0)
  local at = pushes(w, function(t) return t > 0.1 and 0.3 or 0, 0 end, 1.5)
  ok(at and at > 0.85 and at < 1, "a light push is his once the view is ahead: " .. tostring(at))
end)

test("a thumb that only lies on the stick begins no look at any time; one begun goes on till it is let go of",
function()
  local w = drive()
  for i = 1, 200 do
    fake.pad_state.rx, fake.pad_state.ry = 0.14 * math.sin(i / 7), 0.16
    w.step(1, 0.6)
    local m = word("chase", "orb")
    if m.sx ~= 0 or m.sy ~= 0 then error("frame " .. i .. ": the thumb turned the view") end
  end
  for _, c in ipairs({{0.26, 0.26}, {0.13, 0.13}, {0.1, 0}, {0.2, 0}}) do
    fake.pad_state.rx, fake.pad_state.ry = 0, c[1]
    w.step(2, 0.6)
    near(word("chase", "orb").sy, c[2], "the stick at " .. c[1])
  end
end)

test("with a weapon out a fine aim stays fine, and a shot holds the view only once it is ahead again", function()
  local w, gun = drive()
  gun.held, fake.pad_state.rx = 0x1234, 0.13
  w.step(20, 0.6)
  eq(word("chase", "orb").orb, 2) near(word("chase", "orb").sx, 0.13, "a fine aim")
  fake.pad_state.rs, fake.pad_state.rb = true, true
  w.step(20, 0.6)
  eq(word("chase", "orb").orb, 0, "looking behind")
  fake.pad_state.rs = nil
  for i = 1, 30 do
    w.step(1, 0.6)
    local m = word("chase", "orb")
    if m.sx ~= 0 or m.orb ~= 2 then error("frame " .. i .. " of the way back") end
  end
  w.step(40, 0.6)
  eq(word("chase", "orb").orb, 3, "ahead: held while he fires") near(word("chase", "orb").sx, 0.13, "and his aim")
end)

test("a weapon out: the camera stays up and the stick aims; while it fires the view stays put", function()
  local w, gun = drive()
  gun.held = 0x1234
  w.step(30, 0.6)
  ok(w.camOn(), "up") eq(word("chase", "orb").orb, 2, "a weapon is out")
  fake.pad_state.rb = true
  w.step(20, 0.6)
  eq(word("chase", "orb").orb, 3, "fired")
  fake.pad_state.rb = nil
  fake.pad_state.lb, fake.pad_state.rx = true, 1
  w.step(20, 0.6)
  ok(w.camOn(), "L1 held: the camera is still up") eq(word("chase", "orb").sx, 0, "the stick is the wheel's")
  fake.pad_state.lb, fake.pad_state.rx = nil, 0
  gun.held = 0xAAAA
  w.step(20, 0.6)
  eq(word("chase", "orb").orb, 1, "put away")
end)

test("Look speed and Aim speed reach the plugin, and cam_look_invert turns up and down about", function()
  drive()
  local was = word("chase", "oyaw")
  local w = drive({cam_look_speed = 2, cam_aim_speed = 0.5, cam_look_invert = true})
  fake.pad_state.ry = 0.5
  w.step(3, 0.6)
  local m = word("chase", "oyaw")
  near(m.oyaw, was.oyaw * 2, "looking") near(m.ogunyaw, was.ogunyaw / 2, "aiming") eq(m.sy, -0.5)
end)

test("in the in-car view a weapon is aimed too, and the plugin is told once as it is put away", function()
  local w, gun = drive({camera = "inside"})
  fake.event("vicedriftcam:next", "{}")
  w.step(30, 0.6)
  ok((H.word("neck") or ""):find('"in":1', 1, true), "in-car")
  eq(H.word("aim"), nil, "no weapon: not a word")
  gun.held, fake.pad_state.rx = 0x1234, 0.5
  w.step(20, 0.6)
  eq(word("aim", "orb").orb, 2) eq(word("aim", "orb").sx, 0.5)
  gun.held = 0xAAAA
  w.step(20, 0.6)
  eq(word("aim", "orb").orb, 0, "away")
  local n = 0
  for _, e in ipairs(fake.emitted) do if e.name == "vicedriftcam:aim" then n = n + 1 end end
  w.step(60, 0.6)
  local after = 0
  for _, e in ipairs(fake.emitted) do if e.name == "vicedriftcam:aim" then after = after + 1 end end
  eq(after, n, "and no more of it")
end)

test("smooth switching: the plugin is told how long a glide takes, and 0 once the mod is off beside another", function()
  drive()
  near(word("smooth", "s").s, 0.45, "as it comes") eq(word("smooth", "s").walls, 0, "the aircraft half isn't used")
  near(word("smooth", "s").behind, 0.7875, "the look behind where the game itself turns the view")
  near(word("smooth", "s").ahead, 0.669, "and the way back")
  drive({cam_smooth = 0})
  eq(word("smooth", "s").s, 0, "a cut") eq(word("smooth", "s").behind, nil, "and the game's own cut behind him")
  local w = drive()
  fake.event("vicedriftcam:plugin", '{"build":"1.1.0","hooked":false,"other":"ViceUnleashed"}')
  w.step(10, 0.6)
  eq(word("smooth", "s").s, 0, "ViceUnleashed has its own")
end)

test("the in-car view moves by inertia as it comes; a preset picked with an older version stays picked", function()
  local function neck(store)
    local w = drive(nil, nil, nil, {store = store})
    fake.event("vicedriftcam:next", "{}")
    w.step(30, 0.6)
    return word("neck", "inertia")
  end
  local m = neck()
  eq(m.inertia, 1) eq(m.smooth, 1)
  m = neck('{"presets":{"sel":"Drift"}}')
  eq(m.inertia, 0, "Drift moves as it did") near(m.slide, 0.8, "with its own values")
end)
