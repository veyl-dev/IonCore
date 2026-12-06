# IonCore

**IonCore** is an original standalone 3D survival-adventure game for Android and Windows PC. It is not a Roblox experience.

## Engine and targets

- **Engine:** Godot 4.x
- **Language:** GDScript
- **Renderer:** Compatibility renderer for broad mobile GPU support
- **Android:** APK export target
- **Windows:** Desktop export target

## Current playable foundation

- First-person 3D movement and camera.
- Keyboard/mouse controls for PC.
- Touch joystick, touch look zone, and on-screen action buttons for mobile.
- Shardsfall starter region with basalt shelves, water, trees, and glowing Auralith growths.
- Auralith Canopy landmark grove and a Cinderfold mineral cavern.
- An eight-minute day/night lighting and sky cycle.
- Cinderfold mineral cavern with a signposted passage, glowing vents, and rare deposits.
- Harvestable Driftwood, Basalt Shards, Ion Shards, and Glowberries.
- Inventory HUD, hunger, thirst, health, food consumption, and a basic field-meal recipe.
- Flint Edge crafting with a persistent melee damage upgrade.
- Resonance pulse that consumes an Ion Shard and temporarily reveals nearby rare resources.
- Rare Mireglass, Cinder Ore, and Auralith Bloom deposits.
- Local save file for inventory, survival stats, Flint Edge unlock, and expedition quest progress.
- Eira Venn, a two-stage expedition questline, and a live objective tracker.
- Ion Lantern reward with a toggleable player light.\n- Deployable Field Beacons that consume resources, persist between sessions, and can be dismantled for partial material recovery.
- Resource nodes respawn after harvesting.
- Riftmaw and Ash Stalker creatures pursue the player, attack at close range, and drop different resources.

This is an early prototype, not a finished production release. It has not yet been run through Godot or tested on physical Android/Windows devices.

## Open and run

1. Install **Godot 4.3 or newer** from https://godotengine.org/download/.
2. Download or clone this repository and switch to branch `godot/standalone-foundation`.
3. In Godot, choose **Import**, select this folder's `project.godot`, then open the project.
4. Press **F6** or **F5** to run the main scene.

### Controls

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
| Resonance pulse | R | Resonance |
| Toggle Ion Lantern | L | Lantern |\n| Deploy Field Beacon | B | Beacon |\n| Dismantle beacon | E | Use / Harvest (aim at beacon) |
| Eat Glowberry | — | Eat |
| Craft Field Meal | — | Craft Meal |

Walk up to a resource and aim at it, then use Harvest. Aim at the water pool and use Harvest to drink. Gather ingredients and craft a Field Meal.

## Test directly on Android

You can also install the official **Godot Android Editor** on your phone, import this repository folder, and run the project there for an early touch-control test. The Android editor can export Android builds without a separate JDK or Android SDK for the standard export path; a custom Gradle build has additional setup requirements. See the [official Godot Android export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) and [Godot Android downloads](https://godotengine.org/download/android/).

This still means you are running/testing the project through the Godot editor. It does not mean a finished standalone IonCore APK has already been built.

## Export Android APK

1. Install Godot export templates from **Editor → Manage Export Templates**.
2. Install Android Studio / Android SDK and configure the SDK paths in **Editor → Editor Settings → Export → Android**.
3. Add an Android preset in **Project → Export**.
4. Configure the package identifier (for example, `com.ioncore.game`), version, orientation, and architecture.
5. Export a debug APK, install it on your Android device, and test touch controls.

Android export requires the Android SDK and matching Godot export templates. This repository currently contains source files, not a prebuilt APK.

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
  game_state.gd
  hud.gd
  player.gd
  resource_node.gd
  world.gd
```

## Next milestones

- Proper terrain generation, region streaming, caves, and the Hollow Meridian.
- Original wildlife, combat encounters, NPCs, and quest progression.
- Equipment, technology, building, and persistent player bases.
- Audio, animation, VFX, accessibility, graphics settings, and performance profiling.
- Automated project validation and device testing before any production claim.

## License

No third-party game assets are bundled in this prototype. Add a project license before distributing builds.
