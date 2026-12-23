--!nonstrict
-- A lamp: lit at night, dark by day (but the atrium's zone eases it on), with the small unsteadiness of a flame. One of these is on each of the 22 lamps of the scene.
-- The lamp's flame is a particle effect (effects/lamp_flame.wfx, a ParticleEmitter on the child entity "flame") that plays only while the lamp is lit, and wavers with it:
-- the emitter's SpawnScale follows the light. Any other child with a ParticleEmitter (the smoke of a few lamps, see the scene) plays and stops with the flame.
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
	self.ParticleEmitter = world:component("ParticleEmitter")
	self.burning = nil -- nil until the first frame has said whether the lamp is lit
	self.flame = nil
	self.smokes = {}
	for _, child in world:children(self.entity) do
		if world:has(child, self.ParticleEmitter) then
			if world:get_name(child) == "flame" then
				self.flame = child
			else
				table.insert(self.smokes, child)
			end
		end
	end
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

	-- The flame burns while the lamp is lit (it takes a little more light to light it than to keep it: no flapping at dusk). Stopping lets the particles alive play out.
	local first = self.burning == nil
	local burning = lit > (if self.burning then 0.02 else 0.06)
	if burning ~= self.burning then
		self.burning = burning
		for _, entity in { self.flame, table.unpack(self.smokes) } do
			if burning then
				effects:restart(entity)
			else
				effects:stop(entity, first)
			end
		end
	end
	if burning then
		-- SpawnScale multiplies the flame's rate (0 would count as 1): the flame is thinner when the lamp is dim and flares with its waver.
		world:set(self.flame, self.ParticleEmitter, { SpawnScale = math.max(lit * (1 + waver * self.flicker * 2.5), 0.05) })
	end
end

return Flicker
