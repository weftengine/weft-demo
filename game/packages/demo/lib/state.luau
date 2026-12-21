--!nonstrict
-- What the behaviours share: a plain table that the day and night cycle writes and the lamps, the sky and the HUD read.
-- Behaviours are Luau modules that return a table; `require` runs this one once and gives every module the same table.

local State = {
	hour = 8.5, -- the time of day, 0 to 24
	sun_height = 1.0, -- sin of the sun's elevation: 1 at the zenith, below 0 at night
	night = 0.0, -- 0 in daylight, 1 when the lamps are fully on
	day_seconds = 240, -- real seconds for a whole day
	time_scale = 1.0, -- 0 pauses the cycle, 2 doubles it
	free_fly = false, -- the camera is under the player's hands, not on its path
	path_time = 0.0, -- seconds into the fly-through
	loops = 0, -- how many times the fly-through has come round
	hdr_sky = false, -- the sky is the environment map instead of the atmosphere
	balls = 0, -- how many balls are in the hall (the ball thrower counts them)
	hits = 0, -- how many hard hits the balls made (the balls' behaviour counts them)
	flashes = {}, -- where the last hard hits were, for the flash that main.luau draws: { point, age }
	in_atrium = false, -- the camera is inside the atrium's trigger zone
	zone_glow = 0.0, -- 0 to 1: how much the zone lights the lamps in daylight (it eases in and out)
	toast = nil, -- a function(text) that main.luau gives, so that a behaviour can show a line of text
}

return State
