--!nonstrict
-- The day and night cycle, on the entity that has the sun's Light: the sun goes round once every `day_length` seconds,
-- its light fades with its height, and at night the same light becomes a faint moon on the opposite side of the sky.
-- The atmosphere follows the light (see Docs/manual/graphics/sky-and-ibl.md) and the auto-exposure follows the atmosphere.
local State = require("./lib/state")

local DayNight = {}

DayNight.properties = {
	day_length = { type = "number", default = 240, min = 10, max = 3600, category = "Cycle" }, -- seconds for a whole day
	start_hour = { type = "number", default = 9, min = 0, max = 24, category = "Cycle" },
	sun_lux = { type = "number", default = 110000, min = 0, max = 200000, category = "Light" }, -- above the atmosphere
	moon_lux = { type = "number", default = 0.3, min = 0, max = 5, category = "Light" },
	tilt_degrees = { type = "number", default = 25, min = 0, max = 60, category = "Orbit" },
}

local function smoothstep(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- The direction from the ground to the sun at an hour of the day: it rises towards +x, climbs through the south and sets in -x.
local function sun_direction(hour: number, tilt: number): vector
	local angle = (hour - 6) / 24 * 2 * math.pi
	local east = Vector3(0.9, 0, 0.436)
	local south = Vector3(-0.436, 0, 0.9)
	local up = Vector3(0, 1, 0)
	local climb = up * math.cos(tilt) + south * math.sin(tilt)
	return (east * math.cos(angle) + climb * math.sin(angle)):normalized()
end

function DayNight.on_awake(self)
	local override = settings:get("demo.start_hour")
	State.hour = if override >= 0 then override else self.start_hour
	State.day_seconds = self.day_length
	self.Transform = world:component("Transform")
	self.Light = world:component("Light")
end

function DayNight.on_update(self, dt)
	State.day_seconds = self.day_length
	State.hour = (State.hour + dt * State.time_scale * 24 / self.day_length) % 24

	local to_sun = sun_direction(State.hour, math.rad(self.tilt_degrees))
	State.sun_height = to_sun.y
	State.night = 1 - smoothstep(-0.06, 0.1, to_sun.y)

	-- Day: the sun, fading out at the horizon. Night: the moon on the other side of the sky.
	local shining = to_sun
	local color = Vector3(1, 1, 1)
	local lux = self.sun_lux * smoothstep(-0.02, 0.04, to_sun.y)
	if to_sun.y < -0.02 then
		shining = -to_sun
		color = Vector3(0.62, 0.74, 1.0)
		lux = self.moon_lux * smoothstep(-0.02, -0.15, to_sun.y)
	end
	world:set(self.entity, self.Transform, { Rotation = Quat.lookAt(-shining, Vector3(0, 1, 0)) })
	world:set(self.entity, self.Light, { Color = color, Intensity = lux })
end

return DayNight
