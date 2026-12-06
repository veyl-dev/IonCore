# IonCore

**IonCore** is an original standalone 3D survival-adventure game for Android and Windows PC. It is not a Roblox experience.

## Engine and targets

- **Engine:** Godot 4.x
- **Language:** GDScript
- **Renderer:** Compatibility renderer for broad mobile GPU support
- **Android:** APK export target
- **Windows:** Desktop export target

## Current prototype systems

- First-person movement, camera look, and keyboard/mouse controls.
- Android touch joystick, touch look zone, and on-screen action controls.
- Shardsfall starter region, Auralith Canopy crystal grove, Murkglass Fen wetland, and Cinderfold mineral cavern.
- Eight-minute day/night lighting and sky cycle.
- Harvestable Driftwood, Basalt Shards, Ion Shards, Glowberries, Mireglass, Cinder Ore, and Auralith Bloom.
- Inventory, hunger, thirst, health, food consumption, and Field Meal crafting.
- Flint Edge equipment unlock with increased melee damage.
- Resonance pulse that consumes an Ion Shard and reveals nearby rare resources.
- Eira Venn NPC with a two-stage expedition quest and live objective tracker.
- Ion Lantern quest reward with a toggleable player light.
- Riftmaw and Ash Stalker hostile creatures with different stats and drops.
- Deployable Field Beacons that consume materials, persist between sessions, and can be dismantled for partial material recovery.
- Local save data for inventory, survival stats, equipment unlock, quest progress, player position, and Field Beacon positions.
- Harvestable resource nodes respawn after use.

This is an early prototype, not a finished production release. It has not yet been opened in Godot or tested on physical Android/Windows devices.

## Open and run

1. Install **Godot 4.3 or newer** from https://godotengine.org/download/.
2. Download or clone this repository and switch to branch `godot/standalone-foundation`.
3. In Godot, choose **Import**, select this folder's `project.godot`, then open the project.
4. Press **F6** or **F5** to run the main scene.

## Controls

| Action | PC | Mobile |
|---|---|---|
| Move | WASD | Left virtual joystick |
| Look | Mouse | Drag in upper-right look zone |
| Jump | Space | Jump button |
| Harvest / interact | E | Use / Harvest |
| Strike | F | Strike |
| Eat Glowberry | 1 | Eat |
| Craft Field Meal | 2 | Craft Meal |
| Craft Flint Edge | 3 | Flint Edge |
| Consume Field Meal | 4 | Use Meal |
| Resonance pulse | R | Resonance |
| Toggle Ion Lantern | L | Lantern |
| Deploy Field Beacon | B | Beacon |
| Dismantle beacon | E while aiming at it | Use / Harvest while aiming at it |

Walk up to a resource, aim at it, and interact. Aim at the spring pool and interact to drink. Find Eira Venn near the starting area to begin the expedition. Explore Cinderfold for the rare resources needed to complete her survey.

## Test directly on Android

You can install the official **Godot Android Editor** on your phone, import this repository folder, and run the project there for an early touch-control test. Android editor support and export setup can vary by device and Godot version. Follow the official [Godot Android export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) and [Godot Android downloads](https://godotengine.org/download/android/).

This is editor-based testing, not a finished standalone IonCore APK.

## Export Android APK

1. Install the matching Godot export templates.
2. Configure the Android export environment using the official Godot Android export guide.
3. Add an Android preset in **Project → Export**.
4. Configure the package identifier (for example, `com.ioncore.game`), version, orientation, and architecture.
5. Export a debug APK, install it on your Android device, and test touch controls.

A successful multiplatform build is available in [GitHub Actions run #37](https://github.com/veyl-dev/IonCore/actions/runs/47597352890). Open the run and download the `IonCore-Android-debug` artifact for Android or `IonCore-Windows-debug` for Windows from the **Artifacts** section. Artifacts expire after 14 days; future successful runs publish fresh artifacts. These are development builds for testing, not store releases.

## Export Windows

1. Install the matching Godot export templates.
2. Add a Windows Desktop preset in **Project → Export**.
3. Export the executable.

## Project structure

```
project.godot
scenes/
  main.tscn
scripts/
  beacon.gd
  eira_venn.gd
  game_state.gd
  hud.gd
  player.gd
  resource_node.gd
  riftmaw.gd
  world.gd
docs/
  TESTING.md
```

## Next milestones

- More varied procedural terrain, region streaming, caves, and the Hollow Meridian.
- More creatures, NPCs, quests, and encounter variety.
- Expanded equipment, technology, and modular base-building.
- Audio, animation, VFX, accessibility, graphics settings, and performance profiling.
- Automated project validation and device testing before any production claim.

## License

No third-party game assets are bundled in this prototype. Add a project license before distributing builds.
