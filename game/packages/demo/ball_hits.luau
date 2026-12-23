--!nonstrict
-- On each ball (the thrower adds it): counts the hard hits, flashes where they were, throws sparks off them (effects/hit_sparks.wfx), and says what a loud one hit.
-- It listens to on_collision_enter, so the physics reports this ball's collisions; `contact.speed` is how fast the two came together (m/s)
-- and `contact.surface` the name of the other's physics material ("stone" for the hall, see physics/stone.wphy).
local State = require("./lib/state")

local BallHits = {}

-- The turn that takes +Y to `normal`: the sparks' cone points along the effect's up, so a hit on a wall throws them out of the wall.
local function up_to(normal: vector): Quat
	local axis = Vector3(0, 1, 0):cross(normal)
	if axis:length() < 1e-4 then
		return if normal.y >= 0 then Quat.identity else Quat.axisAngle(Vector3(1, 0, 0), math.pi)
	end
	return Quat.axisAngle(axis:normalized(), math.acos(math.clamp(normal.y, -1, 1)))
end

BallHits.properties = {
	hard_speed = { type = "number", default = 3, min = 0, max = 50, category = "Hits" }, -- from this speed a hit counts and flashes
	loud_speed = { type = "number", default = 8, min = 0, max = 50, category = "Hits" }, -- from this one it also says so
}

function BallHits.on_awake(self)
	self.last_toast = -10
end

function BallHits.on_collision_enter(self, other, contact)
	if contact.speed < self.hard_speed then
		return
	end
	State.hits += 1
	table.insert(State.flashes, { point = contact.point, age = 0 })
	-- `contact.normal` points from the ball to what it hit: the surface faces the other way.
	effects:play("res://effects/hit_sparks.wfx", contact.point, up_to(-contact.normal))
	local now = task.time()
	if contact.speed >= self.loud_speed and now - self.last_toast > 1.2 and State.toast then
		self.last_toast = now
		local what = if contact.surface ~= "" then ` on {contact.surface}` else ""
		State.toast(string.format("Thud%s, %.0f m/s", what, contact.speed))
	end
end

return BallHits
