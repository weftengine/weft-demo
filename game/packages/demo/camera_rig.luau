--!nonstrict
-- The camera: a fly-through of the building along a spline (Catmull-Rom through the keyframes below), and a free-fly mode on the F key.
-- Mouse look needs the right mouse button, so the pointer stays free for the interface.
local State = require("./lib/state")

local CameraRig = {}

CameraRig.properties = {
	path_speed = { type = "number", default = 1.0, min = 0, max = 10, category = "Fly-through" }, -- 2 flies twice as fast
	free_speed = { type = "number", default = 4.0, min = 0.5, max = 40, category = "Free fly" }, -- metres per second
	fast_factor = { type = "number", default = 4.0, min = 1, max = 20, category = "Free fly" }, -- with Shift held
	sensitivity = { type = "number", default = 0.0025, min = 0.0002, max = 0.02, step = 0.0001, category = "Free fly" },
	fov = { type = "number", default = 70, min = 20, max = 120, category = "Lens" },
}

-- Where the camera is, where it looks, and how many seconds it takes to get to the next one. The path comes back to its start.
local KEYS = {
	{ at = Vector3(-12.0, 1.7, 0.0), look = Vector3(0, 2.6, 0), seconds = 9 },
	{ at = Vector3(-5.0, 1.7, 0.9), look = Vector3(6, 2.3, -1), seconds = 9 },
	{ at = Vector3(3.0, 1.8, 1.6), look = Vector3(9, 2.6, 3.7), seconds = 8 },
	{ at = Vector3(9.5, 1.8, 0.4), look = Vector3(14, 2.8, 0), seconds = 8 },
	{ at = Vector3(10.5, 2.4, -2.6), look = Vector3(3, 4.0, -4.8), seconds = 9 },
	{ at = Vector3(3.5, 1.7, -2.6), look = Vector3(-6, 3.0, -4.2), seconds = 9 },
	{ at = Vector3(-6.0, 3.2, -1.5), look = Vector3(-8, 6.5, 3.0), seconds = 8 },
	{ at = Vector3(-6.5, 7.6, 0.2), look = Vector3(4, 7.8, 0.5), seconds = 10 },
	{ at = Vector3(6.0, 7.7, -0.4), look = Vector3(-8, 8.0, 0.2), seconds = 10 },
	{ at = Vector3(-1.0, 4.4, 1.0), look = Vector3(-12, 2.0, 0), seconds = 10 },
}

local function catmull(p0: vector, p1: vector, p2: vector, p3: vector, t: number): vector
	local t2 = t * t
	local t3 = t2 * t
	return (p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * 0.5
end

local TOTAL = 0
for _, key in KEYS do
	TOTAL += key.seconds
end

-- The position and the point looked at, `time` seconds into the path.
local function sample(time: number): (vector, vector)
	time = time % TOTAL
	local index = 1
	while time >= KEYS[index].seconds do
		time -= KEYS[index].seconds
		index += 1
	end
	local count = #KEYS
	local function key(i: number)
		return KEYS[(i - 1) % count + 1]
	end
	local u = time / KEYS[index].seconds
	u = u * u * (3 - 2 * u) * 0.35 + u * 0.65 -- eased a little at each key so the camera does not look metronomic
	local at = catmull(key(index - 1).at, key(index).at, key(index + 1).at, key(index + 2).at, u)
	local look = catmull(key(index - 1).look, key(index).look, key(index + 1).look, key(index + 2).look, u)
	return at, look
end

-- Turns the camera to look at a point, remembering the angles for the free-fly mode.
local function aim(self, at: vector, look: vector)
	local forward = (look - at):normalized()
	self.yaw = math.atan2(-forward.x, -forward.z)
	self.pitch = math.asin(forward.y)
end

function CameraRig.on_awake(self)
	self.Transform = world:component("Transform")
	self.CameraComponent = world:component("CameraComponent")
	self.yaw = 0
	self.pitch = 0
	State.path_time = settings:get("demo.start_time")
	-- `demo.view` puts the camera somewhere (and the player's hands on it): the pictures of the README are taken from places the fly-through does not stop at.
	local view = {}
	for number in string.gmatch(settings:get("demo.view"), "%-?[%d%.]+") do
		table.insert(view, tonumber(number))
	end
	if #view == 6 then
		State.free_fly = true
		self.free_at = Vector3(view[1], view[2], view[3])
		aim(self, self.free_at, Vector3(view[4], view[5], view[6]))
	end
	-- F switches between the path and the player's hands.
	self.connection = input.action_fired:connect(function(action)
		if action == "toggle_free_fly" then
			State.free_fly = not State.free_fly
			if State.free_fly then
				self.free_at = world:get(self.entity, self.Transform).Position
			end
		end
	end)
end

function CameraRig.on_destroy(self)
	self.connection:disconnect()
end

function CameraRig.on_start(self)
	world:set(self.entity, self.CameraComponent, { FovDegrees = self.fov })
end

local function rotation(self)
	return Quat.axisAngle(Vector3(0, 1, 0), self.yaw) * Quat.axisAngle(Vector3(1, 0, 0), self.pitch)
end

function CameraRig.on_update(self, dt)
	if not State.free_fly then
		State.path_time += dt * self.path_speed
		local loops = math.floor(State.path_time / TOTAL)
		State.loops = loops
		local at, look = sample(State.path_time)
		aim(self, at, look)
		world:set(self.entity, self.Transform, { Position = at, Rotation = rotation(self) })
		return
	end

	-- Free fly: WASD on the horizontal plane of the view, E and Q up and down, Shift to hurry, the right button to look.
	if input:is_held("look_enable") then
		self.yaw -= (input:get_strength("look_right") - input:get_strength("look_left")) * self.sensitivity
		self.pitch -= (input:get_strength("look_down") - input:get_strength("look_up")) * self.sensitivity
		self.pitch = math.clamp(self.pitch, -1.5, 1.5)
	end
	local q = rotation(self)
	local forward = q * Vector3(0, 0, -1)
	local right = q * Vector3(1, 0, 0)
	local move = forward * (input:get_strength("move_forward") - input:get_strength("move_back"))
		+ right * (input:get_strength("move_right") - input:get_strength("move_left"))
		+ Vector3(0, 1, 0) * (input:get_strength("move_up") - input:get_strength("move_down"))
	local speed = self.free_speed * (if input:is_held("fast") then self.fast_factor else 1)
	local at = self.free_at + move * speed * dt
	self.free_at = at
	world:set(self.entity, self.Transform, { Position = at, Rotation = q })
end

return CameraRig
