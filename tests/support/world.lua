-- The stand-in world for ViceDriftCam's offline tests: ViceShift's own (sim.lua), with this mod's
-- event names, settings and plugin. Run from the repository's root:  lua5.4 tools/test.lua
local f = assert(io.open("tests/support/sim.lua", "rb"), "run the tests from the repository's root")
local text = f:read("a"):gsub("viceshift:", "vicedriftcam:"):gsub("H%.with%({ignition = false}%)", "H.CONFIG")
f:close()
local H = assert(load(text, "@tests/support/sim.lua"))()
H.PLUGIN = '{"build":"1.1.0","hooked":true,"other":"","smooth":true,"orbit":true,"looks":true,"glides":true,' ..
  '"inertia":true,"brief":true,"aim":true,"walls":true}'

-- What the mod told the plugin last under NAME (state, chase, neck, ...), or nil
function H.word(name)
  for i = #fake.emitted, 1, -1 do
    if fake.emitted[i].name == "vicedriftcam:" .. name then return fake.emitted[i].json end
  end
end
return H
