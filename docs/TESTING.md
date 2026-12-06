# IonCore prototype test plan

This checklist is for the standalone Godot prototype. The project import/script parse and headless scene smoke test run in GitHub Actions; this checklist covers manual desktop and device validation.

## Editor / desktop smoke test

- [ ] Import `project.godot` in Godot 4.3+ without parse or import errors.
- [ ] Run the main scene.
- [ ] Confirm the player spawns above the terrain and settles on the ground.
- [ ] Confirm WASD movement, mouse look, jump, and Escape cursor release work.
- [ ] Confirm the HUD shows health, hunger, thirst, and inventory.
- [ ] Harvest each resource type; verify inventory increases.
- [ ] Confirm depleted nodes respawn.
- [ ] Observe the lighting and sky transition between day and night.
- [ ] Aim at the spring pool and use E; verify thirst increases.
- [ ] Let a Riftmaw approach; verify it damages the player.
- [ ] Strike a Riftmaw until defeated; verify it drops an Ion Shard.
- [ ] Encounter the faster Ash Stalker in Cinderfold; verify it is tougher and drops Cinder Ore.
- [ ] Eat a Glowberry and craft a Field Meal.
- [ ] Consume a Field Meal and verify hunger, thirst, and health increase.
- [ ] Gather 3 Driftwood and 4 Basalt Shards; craft a Flint Edge and confirm damage increases.
- [ ] Gather an Ion Shard; use Resonance and confirm nearby rare deposits glow.
- [ ] Explore Murkglass Fen for Mireglass, then Cinderfold for Cinder Ore and Auralith Bloom.
- [ ] Find Eira Venn and begin the First Expedition quest.
- [ ] Turn in the first expedition materials and receive an Ion Lantern.
- [ ] Toggle the Ion Lantern on and off.
- [ ] Complete the Frontier Survey and confirm quest progress remains complete after relaunch.
- [ ] Gather beacon materials and deploy a Field Beacon on clear ground.
- [ ] Close and relaunch; confirm the Field Beacon returns in the same location.
- [ ] Dismantle a Field Beacon and verify partial material recovery.
- [ ] Close and relaunch; verify inventory and survival stats persist.

## Android device test

- [ ] Export a debug APK using the matching Godot export templates and Android SDK.
- [ ] Install on a physical Android device.
- [ ] Confirm the left joystick moves the character in all directions.
- [ ] Drag in the upper-right look zone to rotate the camera.
- [ ] Confirm the expedition objective remains visible and updates after speaking to Eira.
- [ ] Confirm Harvest, Strike, Jump, Eat, Craft Meal, Flint Edge, Resonance, Lantern, and Beacon buttons are reachable and responsive.
- [ ] Rotate the device only if the selected project orientation permits it; check that HUD remains usable.
- [ ] Background and resume the app; verify save behavior and no stuck touch inputs.
- [ ] Test performance on a lower/mid-range device and reduce world density if needed.

## Known prototype limitations

- This is a small test region, not the planned full open world.
- Trees and crystal growths are currently decorative meshes.
- No multiplayer, cloud saves, controller support, full modular building system, or full crafting tree is included yet.
- Creature AI, combat, and the two-stage quest are prototype systems that need balancing.
- Player inventory, survival stats, quest stage, position, facing, and Field Beacon positions save locally. Other world changes are not persistent.
- Do not treat this build as production-ready until the checklist passes and the known limitations are addressed.
