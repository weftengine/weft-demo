--!nonstrict
-- The demo's entry script. It runs once, when the game starts, after the entry scene (scenes/sponza.wscn) is loaded:
-- it defines the settings and the input actions, makes the physics bodies of the hall, opens the user interface and wires the keys.
-- The camera, the sun and the lamps are behaviours (camera_rig, day_night, flicker): see their files.
local State = require("./lib/state")

local Transform = world:component("Transform")
local ModelRenderer = world:component("ModelRenderer")
local SkyEnvironment = world:component("SkyEnvironment")

-- Settings: what the player changes is kept in user://settings.xml, and only what differs from these defaults.
settings:define("demo.start_hour", { type = "number", default = -1, min = -1, max = 24, help = "The time of day the game starts at (-1: the sun's own start_hour)." })
settings:define("demo.start_time", { type = "number", default = 0, min = 0, max = 100000, help = "Seconds into the fly-through the game starts at (for benchmarks and screenshots)." })
settings:define("demo.hdr_sky", { type = "bool", default = false, help = "Start with the environment map as the sky instead of the atmosphere." })
settings:define("demo.debug_draw", { type = "bool", default = false, help = "Draw the physics boxes and the lamps over the picture (F3)." })
settings:define("demo.show_hud", { type = "bool", default = true, help = "Show the information panel." })
settings:define("demo.show_help", { type = "bool", default = true, help = "Show the list of keys." })

-- Input actions. A context is a name the game chooses; the router fires the actions of the active contexts only.
input.map:add_situation({ "play" })
local function action(name, bindings, analog, help)
	input.map:add_action(name, { "play" }, bindings, analog, help or "")
end
action("move_forward", { "W", "Joy LY-" }, true, "Fly forward (free fly)")
action("move_back", { "S", "Joy LY+" }, true, "Fly back")
action("move_left", { "A", "Joy LX-" }, true, "Fly left")
action("move_right", { "D", "Joy LX+" }, true, "Fly right")
action("move_up", { "E" }, true, "Fly up")
action("move_down", { "Q" }, true, "Fly down")
action("fast", { "Shift" }, true, "Fly faster")
action("look_enable", { "Mouse Right" }, true, "Hold to look around")
action("look_left", { "Mouse X-", "Joy RX-" }, true)
action("look_right", { "Mouse X+", "Joy RX+" }, true)
action("look_up", { "Mouse Y-", "Joy RY-" }, true)
action("look_down", { "Mouse Y+", "Joy RY+" }, true)
action("toggle_free_fly", { "F", "Joy Y" }, false, "Free fly or fly-through")
action("throw_ball", { "Mouse Left", "Joy RB" }, false, "Throw a ball")
action("clear_balls", { "C" }, false, "Remove the balls")
action("time_faster", { "Equal", "KpPlus" }, false, "Faster day")
action("time_slower", { "Minus", "KpMinus" }, false, "Slower day")
action("time_pause", { "P" }, false, "Pause the day")
action("hour_back", { "BracketLeft" }, false, "One hour back")
action("hour_forward", { "BracketRight" }, false, "One hour forward")
action("toggle_sky", { "M" }, false, "Atmosphere or environment map")
action("toggle_help", { "H" }, false, "Show or hide the keys")
action("toggle_hud", { "F2" }, false, "Show or hide the panel")
action("toggle_options", { "Tab" }, false, "Options")
action("toggle_debug", { "F3" }, false, "Debug drawing")
input.contexts = { "play" }
game.set_escape_quits(true)

-- The camera, the sun and the lamps are behaviours that scenes/sponza.wscn carries (select the entity in the editor to see their properties).

-- Physics: the floor and the columns of the hall, so that the balls the player throws have something to bounce on.
-- (The model has no collision shapes yet; these boxes are put where its floor and its colonnade are.)
local static_boxes = {}
local function static_box(name, position, half)
	table.insert(static_boxes, { position, half })
	local entity = world:create_entity(name)
	world:set(entity, Transform, { Position = position, Rotation = Quat.identity, Scale = Vector3(1, 1, 1) })
	local body = BodyDesc.new()
	body.shape = PhysicsShape.box(half)
	body.motion = "static"
	body.restitution = 0.6
	physics:add_body(entity, body)
	return entity
end
static_box("Floor", Vector3(0, -0.5, 0), Vector3(14, 0.5, 6))
local columns = 0
for _, x in { 8.33, 4.21, 0.14, -3.9, -8.08 } do
	for _, z in { -3.66, 3.66 } do
		columns += 1
		static_box(`Column_{columns}`, Vector3(x, 1.5, z), Vector3(0.5, 1.5, 0.5))
	end
end

-- Balls: thrown from the camera along its view, each with a material of materials/ over the same model. At most 40 stay.
local ball_model = models:load("res://models/props/ball.glb")
local ball_materials = {
	materials:load("res://materials/chrome.wmat"),
	materials:load("res://materials/gold.wmat"),
	materials:load("res://materials/red_rubber.wmat"),
	materials:load("res://materials/blue_plastic.wmat"),
	materials:load("res://materials/emissive_orb.wmat"),
}
local balls = {}
local thrown = 0
local function throw_ball()
	local camera = world:lookup("Camera")
	local placed = world:get(camera, world:component("WorldTransform"))
	local forward = placed.Rotation * Vector3(0, 0, -1)
	thrown += 1
	local ball = world:create_entity("Ball " .. thrown)
	world:set(ball, Transform, { Position = placed.Position + forward * 0.8, Rotation = Quat.identity, Scale = Vector3(0.3, 0.3, 0.3) })
	world:set(ball, ModelRenderer, { Model = ball_model, Material = ball_materials[(thrown - 1) % #ball_materials + 1] })
	local body = BodyDesc.new()
	body.shape = PhysicsShape.sphere(0.15)
	body.mass = 2
	body.restitution = 0.55
	body.friction = 0.4
	body.bullet = true
	physics:add_body(ball, body)
	physics:set_linear_velocity(ball, forward * 11)
	table.insert(balls, ball)
	if #balls > 40 then
		world:destroy(table.remove(balls, 1))
	end
end
local function clear_balls()
	for _, ball in balls do
		world:destroy(ball)
	end
	table.clear(balls)
end

-- The sky: the atmosphere follows the sun; M switches to a picture of a sky (an environment map) for comparison.
State.hdr_sky = settings:get("demo.hdr_sky")
local sky = world:lookup("Sky")
local sky_map = environments:load("res://models/sponza/textures/kloppenheim_05_4k.hdr")
local function apply_sky()
	if State.hdr_sky then
		-- The picture is bright at 13 stops; it is dimmed with the night so the lamps still show.
		world:set(sky, SkyEnvironment, { Source = 1, Map = sky_map, BrightnessStops = 12.5 - 14 * State.night })
	else
		world:set(sky, SkyEnvironment, { Source = 0, BrightnessStops = 0 })
	end
end

-- The user interface: a RmlUi document with a data model. The table is the single source of truth; `dirty` tells the document.
local graphics = { "shadows", "gtao", "taa", "bloom" }
local hud = {
	fps = "", frame = "", low = "", clock = "", phase = "", mode = "", loops = "0", balls = "0", sky = "Atmosphere", speed = "1x",
	show_hud = settings:get("demo.show_hud"), show_help = settings:get("demo.show_help"), options_open = false, toast = "", has_toast = false, debug = settings:get("demo.debug_draw"),
	shadows = settings:get("graphics.shadows"), gtao = settings:get("graphics.gtao"), taa = settings:get("graphics.taa"), bloom = settings:get("graphics.bloom"),
	keys = {},
}
for _, entry in {
	{ "W A S D", "Fly (free fly), Shift to hurry", true },
	{ "Right mouse", "Hold to look around (free fly)", true },
	{ "toggle_free_fly", "Free fly or fly-through" },
	{ "Left mouse", "Throw a ball", true },
	{ "toggle_sky", "Atmosphere or environment map" },
	{ "time_pause", "Pause the day" },
	{ "=  and  -", "Faster or slower day", true },
	{ "[  and  ]", "One hour back or forward", true },
	{ "toggle_options", "Options" },
	{ "toggle_hud", "Hide the panel" },
	{ "toggle_help", "Hide this list" },
} do
	table.insert(hud.keys, { key = if entry[3] then entry[1] else input:get_label(entry[1]), text = entry[2] })
end
local model

-- A line of text over the picture for a couple of seconds. The task waits, in game time, and takes the line back unless a newer one replaced it.
local function show_toast(text)
	hud.toast = text
	hud.has_toast = true
	model:dirty("toast")
	model:dirty("has_toast")
	task.delay(2.5, function()
		if hud.toast == text then
			hud.has_toast = false
			model:dirty("has_toast")
		end
	end)
end

-- Jumps of the clock are tweens: the hour glides to its target, the long way round when it is shorter.
local function go_to_hour(target)
	local from = State.hour
	local delta = (target - from + 12) % 24 - 12
	tween.value(0, delta, 1.2, function(step)
		State.hour = (from + step) % 24
	end, { ease = "quad_out" })
end

function hud.toggle(event, name)
	local value = not settings:get("graphics." .. name)
	settings:set("graphics." .. name, value)
end
function hud.close_options()
	hud.options_open = false
	model:dirty("options_open")
end
model = ui:open_data_model("hud", hud)
local document = ui:load_document("mod://demo/ui/hud.rml")
assert(document, "the HUD document loads")
document:show()

settings.changed:connect(function(key)
	local name = string.match(key, "^graphics%.(%w+)$")
	if name and hud[name] ~= nil then
		hud[name] = settings:get(key)
		model:dirty(name)
	end
end)

-- Frame times for the benchmark readout: the last 10 seconds, with the 1 % low (the frame time that 99 % of the frames beat).
local frames, cursor, window = {}, 0, 600
local sorted = {}
local since_readout = 1 -- the first frame fills the panel
local sky_shown = nil
ui:on_update(function(dt)
	if dt <= 0 then
		return
	end
	-- Debug drawing lasts one frame: it is asked for again each frame, in the world's own units.
	if hud.debug then
		for _, box in static_boxes do
			debug_draw.box(box[1], box[2], Vector3(0.2, 1, 0.3))
		end
		for _, lamp in world:children(world:lookup("Lamps")) do
			debug_draw.axes(world:get(lamp, Transform).Position, 0.4)
		end
	end
	-- The sky: the atmosphere needs nothing each frame; the map's brightness follows the night.
	if State.hdr_sky or sky_shown ~= State.hdr_sky then
		sky_shown = State.hdr_sky
		apply_sky()
	end
	cursor = cursor % window + 1
	frames[cursor] = dt
	since_readout += dt
	if since_readout < 0.25 then
		return
	end
	since_readout = 0
	local sum, count = 0, 0
	table.clear(sorted)
	for _, value in frames do
		sum += value
		count += 1
		table.insert(sorted, value)
	end
	table.sort(sorted)
	local average = sum / count
	local worst = sorted[math.max(1, math.ceil(count * 0.99))]
	hud.fps = string.format("%.0f", 1 / average)
	hud.frame = string.format("%.1f ms", average * 1000)
	hud.low = string.format("%.0f", 1 / worst)
	local hour = math.floor(State.hour)
	hud.clock = string.format("%02d:%02d", hour, math.floor((State.hour - hour) * 60))
	hud.phase = if State.night > 0.9 then "Night" elseif State.night > 0.1 then "Dusk or dawn" else "Day"
	hud.mode = if State.free_fly then "Free fly" else "Fly-through"
	hud.loops = tostring(State.loops)
	hud.balls = tostring(#balls)
	hud.sky = if State.hdr_sky then "Environment map" else "Atmosphere"
	hud.speed = if State.time_scale == 0 then "paused" else string.format("%gx", State.time_scale)
	model:dirty()
end)

-- Keys.
input.action_fired:connect(function(name)
	if ui.wants_mouse and name == "throw_ball" then
		return -- the click was on the panel
	end
	if name == "throw_ball" then
		throw_ball()
	elseif name == "clear_balls" then
		clear_balls()
	elseif name == "time_faster" then
		State.time_scale = math.min(State.time_scale * 2, 64)
		if State.time_scale == 0 then State.time_scale = 1 end
		show_toast(string.format("Day speed %gx", State.time_scale))
	elseif name == "time_slower" then
		State.time_scale = State.time_scale / 2
		if State.time_scale < 0.1 then State.time_scale = 0 end
		show_toast(string.format("Day speed %gx", State.time_scale))
	elseif name == "time_pause" then
		State.time_scale = if State.time_scale == 0 then 1 else 0
		show_toast(if State.time_scale == 0 then "The day is paused" else "The day goes on")
	elseif name == "hour_back" then
		go_to_hour(State.hour - 1)
	elseif name == "hour_forward" then
		go_to_hour(State.hour + 1)
	elseif name == "toggle_sky" then
		State.hdr_sky = not State.hdr_sky
		show_toast(if State.hdr_sky then "Sky: environment map" else "Sky: atmosphere")
	elseif name == "toggle_help" then
		hud.show_help = not hud.show_help
		settings:set("demo.show_help", hud.show_help)
		model:dirty("show_help")
	elseif name == "toggle_hud" then
		hud.show_hud = not hud.show_hud
		settings:set("demo.show_hud", hud.show_hud)
		model:dirty("show_hud")
	elseif name == "toggle_debug" then
		hud.debug = not hud.debug
	elseif name == "toggle_options" then
		hud.options_open = not hud.options_open
		model:dirty("options_open")
	end
end)

print("demo: ready")
