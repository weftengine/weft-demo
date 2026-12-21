--!nonstrict
-- The atrium's trigger zone: a Collider with IsTrigger on an entity of the scene (it has no mesh and nothing to look at; F3 draws it).
-- The camera has a kinematic body that follows it (scenes/sponza.wscn), so it is the camera that enters and leaves.
-- Coming in shows a toast and eases the lamps on, even in daylight; going out eases them back. Balls fly through the zone too, and are ignored.
local State = require("./lib/state")

local AtriumZone = {}

AtriumZone.properties = {
	lamp_glow = { type = "number", default = 0.6, min = 0, max = 1, category = "Zone" }, -- how much of their light the lamps have inside, by day
	ease_seconds = { type = "number", default = 1.5, min = 0.1, max = 10, category = "Zone" },
}

function AtriumZone.on_awake(self)
	self.MainCamera = world:component("MainCamera")
	self.ease = nil
end

local function ease_to(self, target: number)
	if self.ease then
		self.ease:cancel()
	end
	self.ease = tween.value(State.zone_glow, target, self.ease_seconds, function(value)
		State.zone_glow = value
	end, { ease = "quad_out" })
end

function AtriumZone.on_trigger_enter(self, other)
	if not world:has(other, self.MainCamera) then
		return
	end
	State.in_atrium = true
	ease_to(self, self.lamp_glow)
	if State.toast then
		State.toast("Entered the atrium")
	end
end

function AtriumZone.on_trigger_exit(self, other)
	if not world:has(other, self.MainCamera) then
		return
	end
	State.in_atrium = false
	ease_to(self, 0)
	if State.toast then
		State.toast("Left the atrium")
	end
end

return AtriumZone
