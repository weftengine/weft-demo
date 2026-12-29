# Weft Demo

A showcase and benchmark for the [Weft engine](https://github.com/weftengine/weft): Intel's **New Sponza** with a scripted camera fly-through, a day and night cycle, lamps with a flame that light up at night, people who walk about, a chain that swings when a ball hits it, balls to throw that bounce off its walls and throw sparks, a trigger zone in the atrium, and an
interface, all in Luau and XML data. It grows as the engine does: each feature that lands gets a place in the scene.

![The courtyard at noon](docs/screenshots/day.jpg)

| | |
| --- | --- |
| ![Night](docs/screenshots/night.jpg) | ![Dusk](docs/screenshots/dusk.jpg) |
| ![The sky as an environment map](docs/screenshots/sky-map.jpg) | ![Balls thrown at the hall, a hit's flash and a toast](docs/screenshots/balls.jpg) |
| ![The options panel](docs/screenshots/options.jpg) | ![Night with the PBR Neutral tone mapper](docs/screenshots/neutral.jpg) |
| ![The flame of a lantern at night](docs/screenshots/flames.jpg) | ![Sparks where a ball hit the floor hard](docs/screenshots/sparks.jpg) |
| ![The walkers, with the navigation mesh and the agents drawn](docs/screenshots/walkers.jpg) | ![The chain in the atrium, hit by balls](docs/screenshots/chain.jpg) |

(Screenshots are rendered headless by `tools/screenshots.sh`, which draws on Mesa's software rasterizer, lavapipe, when no GPU is named; these were drawn on a GPU, `WEFT_GPU=nvidia tools/screenshots.sh`. A GPU runs the demo at 60 frames a second and more.)

![The scene in the Weft editor](docs/screenshots/editor.jpg)

## What it shows

Each line is something the engine has today, with the page of the Manual that describes it. The demo uses nothing that is not in the engine.

| What | In the demo | Manual |
| --- | --- | --- |
| Importing a glTF model and its 72 textures | `game/models/sponza/*.wimp`: textures made smaller (`maxSize="2048"`) and compressed (UASTC) on import, BC7 in an export | [Asset import](https://github.com/weftengine/weft/blob/main/Docs/manual/assets/import.md) |
| Scenes as XML | `game/scenes/sponza.wscn`: the model, the sun, the sky, the camera, 22 lamps | [Scenes](https://github.com/weftengine/weft/blob/main/Docs/manual/scenes/scenes.md) |
| Physically based materials | the model's own materials, and `.wmat` documents over the balls (`game/materials/`) | [Materials](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/materials.md) |
| Sun with cascaded shadow maps | the `Sun` entity, a directional `Light` in lux | [Shadows](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/shadows.md) |
| Atmosphere sky and image-based lighting | the `Sky` entity follows the sun; M switches to an environment map (the `.hdr` of the download) | [Sky and IBL](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/sky-and-ibl.md) |
| Photometric lights, auto-exposure, tone mapping | 110 000 lux of sun, 1 200 cd lamps, 0.3 lux of moon: the exposure adapts from noon to midnight and does not lift the night to day. Both the exposure (`ExposureMode`, `ExposureCompensation`) and the tone mapper are fields of the scene's `PostProcess`; **T** switches GT7 and PBR Neutral from Luau | [Exposure and tone mapping](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/tone-mapping.md#exposure-and-tone-mapping-in-a-scene) |
| Point lights | 22 lamps, lit at night | [Models, lights, cameras](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/models-lights-cameras.md) |
| GTAO, TAA, bloom | the `PostProcess` component; the Options panel switches them (player settings) | [Post-processing](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/post-processing.md) |
| Ray tracing | the Options panel switches ray-traced shadows, reflections and ambient occlusion (player settings `graphics.ray_traced_*`, on a GPU that can trace rays) | [Ray-traced shadows](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/ray-traced-shadows.md), [Ray-traced reflections and AO](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/ray-traced-reflections.md) |
| Global illumination | the `Global illumination` entity: a `GiVolume` of 32 by 17 by 16 m over the hall, a probe every 1.5 m, so the sun's light bounces off the stone into the arcades; the Options panel switches it (`graphics.gi`) | [Global illumination](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/global-illumination.md) |
| Levels of detail | New Sponza's big meshes are imported with levels of detail as clusters of triangles, and the GPU draws, cluster by cluster, the coarsest level whose error stays under a pixel; the dev overlay (**F1**) colours the clusters (View: *Mesh clusters*) and has the error's slider | [Levels of detail](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/models-lights-cameras.md#levels-of-detail) |
| Profiler | the benchmark readout is a zone of its own (`profiler.zone`) and the balls a plot (`profiler.plot`), next to the engine's zones in Tracy | [Dev tools](https://github.com/weftengine/weft/blob/main/Docs/manual/running/devtools.md) |
| **Script behaviours** | `camera_rig` (spline fly-through and free fly), `day_night` (the sun, the moon, the sky), `flicker` (each lamp), `ball_thrower`, `ball_hits`, `atrium`, `wanderer` (each walker) and `chain`: properties in the Inspector (the thrower's physics material is a file picker), callbacks `on_awake`, `on_update`, `on_collision_enter`, `on_trigger_enter` | [Behaviours](https://github.com/weftengine/weft/blob/main/Docs/manual/scripting/behaviours.md) |
| Collision shape of a model | New Sponza is a static **triangle mesh** collider: `<Collision kind="mesh"/>` in `game/models/sponza/*.wimp` and a `Collider` of the `Sponza` entity with its shape set to Model; the balls bounce off the floor, the arches and the walls | [Collision shapes](https://github.com/weftengine/weft/blob/main/Docs/manual/assets/import.md#collision-shapes) |
| Rigidbody and Collider components | the camera's kinematic body (a sphere), the trigger zone (a box), and the balls, whose `Rigidbody` and sphere `Collider` a script sets with `world:set` | [Rigidbodies and colliders](https://github.com/weftengine/weft/blob/main/Docs/manual/physics/rigidbody-and-colliders.md) |
| Physics materials | `game/physics/bouncy.wphy` (the balls) and `stone.wphy` (the building, with its surface name `stone`) | [Physics materials](https://github.com/weftengine/weft/blob/main/Docs/manual/assets/formats.md#wphy-physics-material) |
| Collision and trigger events | a ball's `on_collision_enter(self, other, contact)` counts the hard hits (`contact.speed`), flashes and throws sparks where they were (`contact.point`, `contact.normal`) and says what it hit (`contact.surface`); the atrium's `on_trigger_enter` and `on_trigger_exit` toast and ease the lamps on | [Collision and trigger events](https://github.com/weftengine/weft/blob/main/Docs/manual/physics/rigidbody-and-colliders.md#collision-and-trigger-events) |
| Input actions | 25 actions with contexts, analog and digital, keyboard, mouse and gamepad, rebindable | [Input](https://github.com/weftengine/weft/blob/main/Docs/manual/input/index.md) |
| Settings | `demo.*` keys (start hour, start time, HUD...) and the graphics ones, kept in the player's `settings.xml` | [Settings](https://github.com/weftengine/weft/blob/main/Docs/manual/settings/index.md) |
| Game UI | RmlUi: the panel, the keys, the options and a toast, from a data model that the script updates | [User interface](https://github.com/weftengine/weft/blob/main/Docs/manual/ui/index.md) |
| Tasks and tweens | the toast is a `task.delay`; the clock jumps of `[` and `]` are a `tween.value` | [Tasks](https://github.com/weftengine/weft/blob/main/Docs/manual/scripting/tasks.md), [Tweens](https://github.com/weftengine/weft/blob/main/Docs/manual/scripting/tweens.md) |
| Particle effects | `game/effects/`: `lamp_flame.wfx` (a small additive flame on each of the 22 lamps, `flicker` plays it while the lamp is lit and its `SpawnScale` follows the lamp's waver), `lamp_smoke.wfx` (lit, alpha, depth-sorted smoke with a curl noise above three of the second floor's lamps) and `hit_sparks.wfx` (a burst of streaks that bounce off the floor, played by `effects:play` where a ball hits hard); the Options panel switches them (`graphics.particles`) | [Particle effects](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/particle-effects.md) |
| Navigation and agents | `game/scenes/sponza.Ground-floor.wnav`: the mesh of the courtyard and the galleries' ground floor, baked in the editor from New Sponza's collision; eight `NavAgent` walkers (capsules, 1.7 m) whose `wanderer` behaviour sends each to a random point of the mesh (`navigation:random_point`) and picks another when `navigation.arrived` fires; they steer round each other. **F4** draws the mesh, the agents and their paths (`demo.debug_navigation`) | [Navigation](https://github.com/weftengine/weft/blob/main/Docs/manual/navigation/navigation.md) |
| Joints | a chain of twelve links and a glowing weight, hanging from a beam across the atrium, joined by point `Joint` components; the top one has a `BreakForce` that a hard hit exceeds: `physics.joint_broken` makes a toast, and `chain` puts it back after 20 seconds (`physics:teleport`, `Broken = false`) | [Joints](https://github.com/weftengine/weft/blob/main/Docs/manual/physics/joints.md) |
| Debug drawing | F3 draws the physics shapes (`physics.debug_draw`) and the lamps' axes; the flash of a hard hit is a `debug_draw.sphere` | [Debug drawing](https://github.com/weftengine/weft/blob/main/Docs/manual/graphics/debug-drawing.md) |
| Game manifest, packs, export | `game/game.wgam`; `tools/export.sh` makes a cooked folder that runs on its own | [Manifest](https://github.com/weftengine/weft/blob/main/Docs/manual/packages/game-manifest.md), [Export](https://github.com/weftengine/weft/blob/main/Docs/manual/export/index.md) |
| The editor | open `game/` in it: the hierarchy, the Inspector with the behaviours' properties, Play | [Editor](https://github.com/weftengine/weft/blob/main/Docs/manual/editor/editor.md) |

Left out for now: sound (no licensed recording is part of the demo), animation (New Sponza has none), networking and Steam, and per-slot materials (the ball has one material).

**Physics, and what it costs.** New Sponza is one static triangle-mesh collider, imported with the model (`<Collision kind="mesh"/>`): it adds about 2 seconds to the first import and, in this machine's headless runs, about 4 seconds to the game's start (Jolt builds the mesh's tree when the body is made). 40 thrown balls cost the physics next to nothing.

## Controls

| | |
| --- | --- |
| **F** | free fly or the fly-through |
| **W A S D**, **E Q**, **Shift** | fly, up and down, hurry (free fly); the right mouse button turns the view |
| **Left mouse** | throw a ball (at most 40 stay; **C** clears them) |
| **T** | the tone mapper: GT7 or PBR Neutral |
| **=** and **-**, **P** | faster or slower day, pause the day |
| **[** and **]** | one hour back or forward |
| **M** | the sky: atmosphere or environment map |
| **Tab** | options: shadows, ray tracing, global illumination, GTAO, TAA, bloom, particle effects |
| **F2**, **H**, **F3**, **F4** | hide the panel, hide the list of keys, draw the physics shapes, draw the navigation mesh and the agents |
| **Esc** | quit |

The panel shows the frame rate, the frame time and the 1 % low over the last ten seconds, where the camera is (the atrium's zone), and how many balls hit hard: the demo is also a benchmark, and the fly-through is the same path every time (`demo.start_time` starts it later in the path, `demo.start_hour` at another time of day).

## Run it

You need the .NET 10 SDK, CMake, Ninja, a C and C++ compiler and Git LFS (see the engine's [Building](https://github.com/weftengine/weft/blob/main/Docs/getting-started/building.md)), and a GPU with Vulkan 1.3
(Windows and Linux; macOS needs the engine's untested Metal backend).

```sh
git clone --recurse-submodules https://github.com/weftengine/weft-demo
cd weft-demo
tools/build-engine.sh      # the engine's runtime: NativeAOT, 10 minutes or so (engine/Bin/publish/runtime)
tools/fetch-assets.sh      # New Sponza from Intel: 3.9 GB, checksum verified, 2.1 GB kept in game/models/sponza (tools\fetch-assets.ps1 on Windows)
tools/import.sh            # models, textures and shaders into game/imported: the first time about 4 minutes on a 28-thread machine and 1.6 GB of memory (fewer cores take longer)
tools/run.sh               # runs the game from its folder (any option of `Weft.Runtime --game`: --size 1920x1080, --user <dir>)
```

`tools/run.sh` fetches and imports by itself when it has to. The scripts run only a runtime built from the commit `engine/` is at: after a pull or a `git submodule update` that moves it, they say so, and `tools/build-engine.sh` builds it again. On Windows run `engine\build.ps1 aot` for the runtime and `tools\run.ps1` for the game (`git lfs install` before cloning).

**In the editor:** `dotnet run --project engine/Source/Weft.Editor -- game`, then open `scenes/sponza.wscn` from the Assets panel.

**Export:** `tools/export.sh [linux-x64|win-x64|osx-arm64] [out dir]` writes a folder that runs on its own (`out/<rid>/WeftDemo`): the engine's runtime, the game in a cooked pack (textures in the GPU's form), `CREDITS.md`, `LICENSE` and Intel's
`credits_license.txt`. An export for another platform than the machine's needs the runtime built on that platform (`WEFT_RUNTIME=<its Bin/publish/runtime>`). `WEFT_PACK_KEY` (64 hexadecimal digits) encrypts the pack;
without it the export says so.

## Layout

```text
engine/                the Weft engine, a submodule (pinned to the commit the demo was made for)
game/                  the game folder: what `Weft.Runtime --game` and the editor open
  game.wgam            the manifest: name, version, window, entry scene, icon
  scenes/sponza.wscn   the scene
  scenes/sponza.Ground-floor.wnav   the navigation mesh the editor baked for the walkers
  models/sponza/       Intel's New Sponza (fetched, not in git) and its import settings (in git: they hold the UIDs)
  models/props/        the ball, the capsule and the box (generated by tools/make-ball.py and tools/make-props.py)
  materials/           the .wmat materials of the balls
  effects/             the .wfx particle effects: lamp_flame, lamp_smoke, hit_sparks
  physics/             the .wphy physics materials: bouncy (the balls) and stone (the building)
  packages/demo/       the scripts: main.luau (entry), the behaviours (camera_rig, day_night, flicker, ball_thrower, ball_hits, atrium, wanderer, chain), lib/state.luau, ui/hud.html
tools/                 fetch, build, import, run, export and screenshot scripts
docs/screenshots/      the pictures of this page (tools/screenshots.sh renders them: headless, on the software rasterizer)
.github/workflows/     CI
```

## Continuous integration

`.github/workflows/ci.yml`, on every push and pull request:

1. **assets** (Linux): downloads New Sponza once, checks its SHA-256, and caches the 2.1 GB the game uses (keyed on the checksum; the other jobs and operating systems restore it).
2. **build**, on Linux, Windows and macOS (each on its own runner): builds the engine's runtime with NativeAOT (cached per engine commit), imports the game (cached per engine commit and import settings), smoke-tests it
   (the game runs 120 frames with no GPU; on Linux also rendered on lavapipe, and its screenshot is an artifact), exports it cooked, runs the export, and uploads it as an artifact (`WeftDemo-<rid>`, 7 days). The macOS job may fail without failing the run:
   the engine's Metal backend is written and untested.
3. **release**, on a tag `v*` only: attaches the three archives (with the credits) to a GitHub Release.

Every job has a `timeout-minutes`, and so do the long steps. The caches stay under 6 GB of the 10 GB a repository has.

## Credits

The scene is **"Sponza 2022"** (Intel Sample Library, New Sponza) by Frank Meinl, Katica Putica, Cristiano Siqueira, Timothy Heath, Justin Prazen, Sebastian Herholz, Bruce Cherniak and Anton Kaplanyan, with reference photos by Katica Putica
([princinophoto.com](https://www.princinophoto.com)), under the [Creative Commons Attribution 4.0 International licence](https://creativecommons.org/licenses/by/4.0/). Intel asks for a citation:

```bibtex
@misc{sponza22,
  Author = {Frank Meinl and Katica Putica and Cristiano Siqueira and Timothy Heath and Justin Prazen and Sebastian Herholz and Bruce Cherniak and Anton Kaplanyan},
  Year = {2022},
  Note = {https://www.intel.com/content/www/us/en/developer/topic-technology/graphics-processing-research/samples.html},
  Title = {Intel Sample Library}
}
```

**Changes:** the textures are reduced to 2048 pixels on their longest side and converted to GPU texture formats when the game imports them, and the geometry is repacked for the GPU; nothing else is modified. The scene is not part of this repository:
`tools/fetch-assets.sh` downloads Intel's archive. See [CREDITS.md](CREDITS.md), which is shipped with every export along with Intel's `credits_license.txt` (their preface says the scene is for personal and educational use; this demo is free and non-commercial).

## Licence

The demo's own code and data (scripts, scene, interface, materials, icon, the ball) are under the [Apache License 2.0](LICENSE), like the engine. New Sponza keeps its own licence (above); the libraries the engine uses keep theirs
(see `engine/Legal/`).
