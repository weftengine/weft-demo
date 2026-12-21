--!nonstrict
-- The balls: a behaviour on the camera that throws one along its view, with a material of materials/ over the same model.
-- A ball is an entity of its own (`world:create_unique_entity`) with the Rigidbody and Collider components, set from here, and the `ball_hits` behaviour.
-- The physics material (physics/bouncy.wphy) is a property of this behaviour, so that the scene names the file and the Inspector can change it.
-- At most `max_balls` stay: the oldest goes first.
local State = require("./lib/state")
local BallHits = require("./ball_hits")

local BallThrower = {}

BallThrower.properties = {
	physics_material = { type = "asset", asset = "physicsmaterial", category = "Ball" }, -- friction, bounce and surface name
	speed = { type = "number", default = 11, min = 1, max = 60, category = "Ball" }, -- metres per second
	mass = { type = "number", default = 2, min = 0.1, max = 100, category = "Ball" }, -- kilograms
	radius = { type = "number", default = 0.15, min = 0.05, max = 1, category = "Ball" }, -- metres
	max_balls = { type = "int", default = 40, min = 1, max = 400, category = "Ball" },
}

-- Layer 1 is the camera's own body (it triggers the atrium's zone); the balls ignore it, so that they do not push the camera about.
local ALL_BUT_LAYER_1 = 16381

function BallThrower.on_awake(self)
	self.Transform = world:component("Transform")
	self.WorldTransform = world:component("WorldTransform")
	self.ModelRenderer = world:component("ModelRenderer")
	self.Rigidbody = world:component("Rigidbody")
	self.Collider = world:component("Collider")
	self.model = models:load("res://models/props/ball.glb")
	self.looks = {
		materials:load("res://materials/chrome.wmat"),
		materials:load("res://materials/gold.wmat"),
		materials:load("res://materials/red_rubber.wmat"),
		materials:load("res://materials/blue_plastic.wmat"),
		materials:load("res://materials/emissive_orb.wmat"),
	}
	self.thrown = 0
	self.balls = {}
end

function BallThrower.throw(self)
	local placed = world:get(self.entity, self.WorldTransform)
	local forward = placed.Rotation * Vector3(0, 0, -1)
	self.thrown += 1
	local ball = world:create_unique_entity("Ball")
	-- The model is a sphere of radius 0.5 and so is the collider: the entity's scale makes both the ball's size.
	local size = self.radius * 2
	world:set(ball, self.Transform, { Position = placed.Position + forward * 0.8, Rotation = Quat.identity, Scale = Vector3(size, size, size) })
	world:set(ball, self.ModelRenderer, { Model = self.model, Material = self.looks[(self.thrown - 1) % #self.looks + 1] })
	world:set(ball, self.Collider, { Shape = 1, Radius = 0.5, Material = self.physics_material, Mask = ALL_BUT_LAYER_1 })
	world:set(ball, self.Rigidbody, { Mass = self.mass, LinearDamping = 0.05, AngularDamping = 0.05, Bullet = true, InitialLinearVelocity = forward * self.speed })
	world:add_behaviour(ball, BallHits, {})
	table.insert(self.balls, ball)
	if #self.balls > self.max_balls then
		world:destroy(table.remove(self.balls, 1))
	end
	State.balls = #self.balls
end

function BallThrower.clear(self)
	for _, ball in self.balls do
		world:destroy(ball)
	end
	table.clear(self.balls)
	State.balls = 0
end

return BallThrower
