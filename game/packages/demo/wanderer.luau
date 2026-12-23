--!nonstrict
-- A person who walks about: on an entity with a NavAgent (the navigation system moves it along the baked mesh of the scene's NavMeshVolume, round the other agents).
-- It sends the agent to a random point of the mesh that it can walk to, waits a moment there (the `arrived` signal), and picks another.
-- The camera ignores the walkers and so do the balls: they have no collider.

local Wanderer = {}

Wanderer.properties = {
	range = { type = "number", default = 14, min = 1, max = 100, category = "Walk" }, -- how far from where it stands the next point may be, in metres
	pause_min = { type = "number", default = 0.5, min = 0, max = 30, category = "Walk" }, -- seconds it stands at a point, at least
	pause_max = { type = "number", default = 3, min = 0, max = 30, category = "Walk" }, -- and at most
	give_up = { type = "number", default = 45, min = 5, max = 600, category = "Walk" }, -- seconds after which a walk that has not arrived is replaced by another
}

local function go(self): boolean
	local here = world:get(self.entity, self.Transform).Position
	-- A few tries: a point is `nil` until the mesh exists, and `set_destination` is false when the agent is not on the mesh yet.
	for _ = 1, 4 do
		local point = navigation:random_point(here, self.range)
		if point and navigation:set_destination(self.entity, point) then
			self.walking = 0
			return true
		end
	end
	return false
end

-- Sends the agent somewhere, and tries again every half second until it can (the volume has no mesh in the first frames).
local function start(self)
	self.walking = nil
	task.spawn(function()
		while not go(self) do
			task.wait(0.5)
		end
	end)
end

function Wanderer.on_awake(self)
	self.Transform = world:component("Transform")
	self.walking = nil -- seconds since the last destination, nil while it stands at one
	self.connection = navigation.arrived:connect(function(entity)
		if entity ~= self.entity then
			return
		end
		self.walking = nil
		task.delay(self.pause_min + math.random() * (self.pause_max - self.pause_min), function()
			start(self)
		end)
	end)
	start(self)
end

function Wanderer.on_destroy(self)
	if self.connection then
		self.connection:disconnect()
	end
end

-- A destination that cannot be reached leads the agent to the nearest point that can be, and it never arrives: after `give_up` seconds it goes somewhere else.
function Wanderer.on_update(self, dt)
	if self.walking then
		self.walking += dt
		if self.walking > self.give_up then
			start(self)
		end
	end
end

return Wanderer
