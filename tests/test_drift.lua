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
  drive({cam_smooth = 0})
  eq(word("smooth", "s").s, 0, "a cut")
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
