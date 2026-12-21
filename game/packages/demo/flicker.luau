--!nonstrict
-- A lamp: lit at night, dark by day (but the atrium's zone eases it on), with the small unsteadiness of a flame. One of these is on each of the 23 lamps of the scene.
local State = require("./lib/state")

local Flicker = {}

Flicker.properties = {
	candela = { type = "number", default = 1200, min = 0, max = 20000, category = "Lamp" },
	flicker = { type = "number", default = 0.12, min = 0, max = 1, category = "Lamp" }, -- how much it wavers, 0 to 1
	speed = { type = "number", default = 7, min = 0, max = 30, category = "Lamp" },
	color = { type = "color", default = Vector3(1, 0.46, 0.12), category = "Lamp" },
}

function Flicker.on_awake(self)
	self.Light = world:component("Light")
	-- Each lamp has its own phase, from its entity, so that they do not waver together.
	self.phase = (self.entity % 97) * 0.7
	self.time = 0
end

function Flicker.on_update(self, dt)
	self.time += dt
	local t = self.time * self.speed + self.phase
	local waver = math.sin(t) * 0.5 + math.sin(t * 2.3 + 1.7) * 0.3 + math.sin(t * 5.1 + 0.4) * 0.2
	-- Lit at night, and a little in daylight while the camera is in the atrium (the trigger zone: atrium.luau).
	local lit = math.max(State.night, State.zone_glow)
	local level = lit * self.candela * (1 + waver * self.flicker)
	world:set(self.entity, self.Light, { Intensity = math.max(level, 0), Color = self.color })
end

return Flicker
