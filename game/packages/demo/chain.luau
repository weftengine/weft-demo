--!nonstrict
-- The chain in the atrium: its links, the weight and the beam are entities of the scene with a Rigidbody and a Collider, and every link has a point `Joint` to the one above it
-- (see "Atrium chain" in scenes/sponza.wscn; Docs/manual/physics/joints.md). Balls swing it. The joint of the top link is breakable (`BreakForce`): a hard enough hit tears the chain off
-- its beam, `physics.joint_broken` says so, and this behaviour shows a toast and, a while later, puts the chain back where it hung and joins it again.
local State = require("./lib/state")

local Chain = {}

Chain.properties = {
	reset_seconds = { type = "number", default = 20, min = 1, max = 600, category = "Chain" }, -- how long a torn chain lies before it hangs again
}

local function reset(self)
	-- Everything goes back to where the scene had it, at rest, and then the top joint is joined again (it joins the bodies where they are).
	for _, part in self.parts do
		physics:teleport(part.entity, part.position, part.rotation)
		physics:set_linear_velocity(part.entity, Vector3(0, 0, 0))
		physics:set_angular_velocity(part.entity, Vector3(0, 0, 0))
	end
	world:set(self.top, self.Joint, { Broken = false })
	self.torn = false
end

function Chain.on_awake(self)
	self.Transform = world:component("Transform")
	self.Rigidbody = world:component("Rigidbody")
	self.Joint = world:component("Joint")
	self.parts = {} -- every body of the chain with the pose the scene gave it (the chain's own entity is at the world's origin, so local is world)
	self.top = nil
	for _, child in world:children(self.entity) do
		if world:has(child, self.Rigidbody) then
			local placed = world:get(child, self.Transform)
			table.insert(self.parts, { entity = child, position = placed.Position, rotation = placed.Rotation })
			if world:get_name(child) == "link 1" then
				self.top = child
			end
		end
	end
	assert(self.top, "the chain has a top link, named 'link 1'")
	self.torn = false
	self.connection = physics.joint_broken:connect(function(entity)
		if entity ~= self.top or self.torn then
			return
		end
		self.torn = true
		if State.toast then
			State.toast("The chain snapped")
		end
		task.delay(self.reset_seconds, function()
			reset(self)
		end)
	end)
end

function Chain.on_destroy(self)
	if self.connection then
		self.connection:disconnect()
	end
end

return Chain
