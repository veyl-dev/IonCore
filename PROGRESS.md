# IonCore Development Progress

Branch: `godot/standalone-foundation`
Engine: Godot 4 / GDScript
Renderer: Compatibility (mobile-friendly)
Rule: extend existing systems; do not remove working features without an explicit migration.

## TASK LIST

### Visual upgrades (priority)
1. **DONE** — Review current project, scenes, scripts, autoloads, project settings, and workflow.
2. **DONE** — Upgrade global atmosphere: filmic color palette, sky, fog, sun, ambient light, and night mood.
3. **DONE** — Add mobile-safe animated water material and varied shoreline details.
4. **DONE** — Add stylized ground detail, rock formations, and layered terrain silhouettes.
5. **DONE** — Improve forest trees with layered canopies and subtle low-cost sway.
6. **DONE** — Improve crystal growths with emissive facets and controlled lighting.
7. **DONE** — Add weather controller for rain, snow, and storm moods with capped particles.
8. **DONE** — Add ambient biome audio hooks and spatial sound emitters.
9. **DONE** — Add combat feedback: hit flash, impact particles, and restrained camera shake.
10. **DONE** — Polish title/lobby, character preview, skin selection, and menu layout for phone aspect ratios.
11. **DONE** — Polish HUD, hotbar, minimap radius/heading, inventory and pause navigation.

### World and biomes
12. **DONE** — Add deterministic FastNoiseLite terrain height and biome sampling.
13. **DONE** — Add chunk coordinate model, chunk generation, and near-player chunk loading.
14. **DONE** — Add chunk unloading and safe resource/node lifecycle handling.
15. **DONE** — Add river paths and shoreline blending.
16. **DONE** — Add cave density sampling and underground entrances.
17. **DONE** — Implement lush forest biome profile and smooth boundary blending.
18. **DONE** — Implement desert biome profile and vegetation.
19. **DONE** — Implement snowy tundra biome profile and snow mood.
20. **DONE** — Implement swamp biome profile and water/reed variation.
21. **DONE** — Implement volcanic wasteland biome profile and heat accents.
22. **DONE** — Implement mushroom jungle biome profile and bioluminescence.
23. **DONE** — Implement floating-island biome landmarks.
24. **TODO** — Implement crystal cave biome profile.
25. **TODO** — Add mobile LOD/visibility budgets and MultiMesh foliage batches.

### Mobs and structures
26. **TODO** — Create reusable MobDefinition Resource and biome/time spawn table.
27. **TODO** — Add passive wildlife archetype with idle/walk/flee states and drops.
28. **TODO** — Add neutral creature archetype and defensive AI.
29. **TODO** — Expand hostile AI into explicit idle/roam/alert/chase/attack/hurt/death states.
30. **TODO** — Add day/night spawn weighting and rare boss encounter rules.
31. **TODO** — Add reusable biome structure placement helpers.
32. **TODO** — Add village/camp structure set with interactable NPC points.
33. **TODO** — Add ruins/towers/temples structure set and exploration rewards.
34. **TODO** — Add dungeon rooms, encounters, and treasure containers.
35. **TODO** — Add hidden secrets and biome-specific loot.

### RPG systems and data
36. **TODO** — Add ItemDefinition Resource and migrate item metadata without breaking saved inventory.
37. **TODO** — Add equipment slots, equipment stats, and persistent equipment state.
38. **TODO** — Add player XP, levels, and reward progression.
39. **TODO** — Add skill definitions and unlock progression.
40. **TODO** — Add Recipe Resource and data-driven crafting while preserving current recipes.
41. **TODO** — Add QuestDefinition Resource and migrate existing Eira quest stages safely.
42. **TODO** — Add reusable dialogue data and NPC dialogue choices.
43. **TODO** — Add loot rarity tiers and progression reward tables.

### Stability and delivery
44. **TODO** — Version local save data and add safe defaults/migration.
45. **TODO** — Add bounded world generation and performance safeguards for Android.
46. **TODO** — Review all scripts, node paths, signals, Godot 4 APIs, and runtime edge cases.
47. **TODO** — Run final Godot import, headless smoke test, Android export, and Windows export; fix any failures.

## PREMIUM ART-DIRECTION REFINEMENT PASS
The following tasks supersede earlier visual-completion assumptions where the result still looks placeholder-like. Locked palette: deep indigo, midnight teal, luminous cyan, ion violet, and restrained amber. Shared palette source: `scripts/ion_palette.gd`.

48. **DONE** — Lock shared IonCore palette and rebuild main lighting, ambient tint, rim light, sky gradient, and horizon-matched fog.
49. **DONE** — Add a star field, moon/planet silhouette, and subtle aurora/nebula sky accents with mobile-safe geometry.
50. **DONE** — Rebuild crystal materials with stronger emissive facets, animated pulse, layered fake bloom, and limited colored light spill.
51. **DONE** — Replace the flat hub ground with sculpted height variation and layered dark-soil/moss/mineral color gradients.
52. **DONE** — Replace oversized box ridges, shelves, and boundary walls with angular cliff silhouettes and natural crystal formations while preserving collision paths.
53. **DONE** — Add instanced glowing moss, bioluminescent plants, mushrooms, and low-poly rock scatter.
54. **DONE** — Add mobile-safe ambient spores, dust, fireflies, and crystal sparkles.
55. **DONE** — Add stylized player body/arms and coherent creature silhouettes with glowing cores and readable animation states.
56. **DONE** — Add animated glow pools and shoreline details that match the locked palette.
57. **DONE** — Rebuild HUD vitals as animated segmented/icon bars and unify the glass-panel visual language.
58. **DONE** — Replace mobile action text column with compact glowing icon controls arranged around thumb zones.
59. **DONE** — Upgrade hotbar item icons, stack counts, rarity borders, and selected-slot feedback.
60. **DONE** — Upgrade quest tracker and minimap/radar with clear icons, range ring, and heading indicator.
61. **DONE** — Upgrade lobby transitions and ensure no HUD/gameplay controls appear behind the menu.
62. **DONE** — Add consistent UI typography, spacing, panel corners, focus states, and press feedback.
63. **DONE** — Add restrained audio/visual feedback for UI actions, harvesting, footsteps, and combat.
64. **DONE** — Run a focused visual/performance pass on all upgraded effects and reduce mobile overdraw/light cost.

## STATUS
- DONE: Tasks 1–23 and 48–64.
- IN PROGRESS: Task 24.
- TODO: Tasks 24–47.
- BLOCKED: None.

## CHANGELOG
- 2026-12-06 — Reviewed existing project tree, main scene, autoload, world/player/HUD/mob scripts, project settings, and CI workflow.
- 2026-12-06 — Created this implementation plan; preserved the existing project and branch.
- 2026-12-06 — Added a separate atmosphere profile and applied filmic grading, richer sky/ground colors, tuned fog, warm directional sunlight, and bounded shadow distance without replacing the existing day/night controller.
- 2026-12-06 — Replaced visible water surfaces with subdivided PlaneMesh geometry and a shared animated ShaderMaterial; retained the existing water Area3D and collision shape. Godot import, headless smoke test, Android export, and Windows export passed.
- 2026-12-06 — Added seeded low-poly ground scatter, moss patches, and angular rock outcrops; validated with a successful full CI run.
- 2026-12-06 — Added layered tree canopy lobes and subtle sway animation; added emissive crystal facets and disabled extra crystal point lights on mobile. CI passed Godot import, scene smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added a local weather controller with clear, rain, storm, and snow modes; capped particle counts for mobile, follows the player, and adjusts fog mood. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added four spatial AudioStreamPlayer3D ambience emitters using AudioStreamGenerator, with distinct procedural tone/noise profiles and distance attenuation. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added player camera shake on damage/strikes, creature material hit flashes, and short CPU particle impact bursts. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added an original vector-painted frontier backdrop, responsive centered lobby layout for portrait screens, updated outfit swatches, and a more detailed character preview. Fixed CanvasLayer viewport sizing after CI caught an invalid get_viewport_rect() call. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added a four-slot interactive hotbar, inventory popover panel, pause/resume button and Escape-key pause flow, plus a 50m minimap radius with range rings and throttled redraw. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added deterministic FastNoiseLite height, detail, heat, moisture, and cavern noise samplers with eight biome profiles. Connected the sampler to seeded world setup and procedural ground scatter. Fixed the missing world_generator field caught by CI; full build passed.
- 2026-12-06 — Added WorldChunk mesh/collision generation and a player-centered ChunkStreamer. The streamer keeps the handcrafted 100×100 hub intact and loads 24-unit terrain tiles outside it. Mobile uses lower mesh resolution. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added chunk-coordinate metadata and distance-based unloading with a one-chunk hysteresis margin; freed nodes and collisions are removed from the streamer dictionary. Latest CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added meandering river paths, noise-carved channels, animated water patches, and sand-tinted shore transitions to procedural chunks. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added 3D cave-density sampling and deterministic cave entrance placement. Streamed chunks can now generate a dark cave-mouth arch, glowing crystal markers, and a cave trigger area. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added normalized climate-based biome weights and blended vertex colors across biome borders. Lush forest retains its own ground/rock palette while transitions become gradual. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added desert dune ripples, a dedicated arid vegetation palette, and deterministic MultiMesh succulent clusters in desert chunks. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added snowy tundra snow-drift shaping, a cold vegetation palette, batched snow pine trunks/canopies, and biome-aware automatic snow weather. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added swamp marsh mounds, swamp-tinted river water, small animated marsh pools, and batched reed/cattail vegetation. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added volcanic ridge shaping, batched obsidian spires, animated lava fissure surfaces, and a single desktop-only heat accent light per chunk. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added fungal terrain mounds, giant mushroom stems/caps, emissive cap materials, and batched glow spots. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added floating-island terrain variation and suspended skyland platforms with hanging rock spires, crystal anchors, and platform collision. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Locked the IonCore shared palette and retuned filmic lighting, sky ambient, cyan rim light, indigo/teal sky gradient, and horizon-matched fog.
- 2026-12-06 — Added mobile-safe star field, luminous moon and halo, and animated cyan/violet aurora ribbons.
- 2026-12-06 — Rebuilt landmark and harvestable crystals with faceted emissive materials, animated pulse controller, ground glow, fake bloom shells, and desktop-only colored point lights. CI caught and fixed an unsupported Godot 4.3 glow_levels assignment; final validation passed import, headless scene smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Replaced the flat Shardsfall hub floor with a low-amplitude procedural terrain mesh, matching trimesh collision, vertex-based dark soil/moss gradients, and thin cyan mineral-vein accents. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Replaced the oversized hub ridge, fen shelf, and perimeter wall blocks with deterministic collidable faceted cliff formations and small exposed Ion seams; rebuilt Cinderfold side ribs, overhang rocks, and endstones. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added seeded MultiMesh batches for luminous grass blades, violet mushroom caps, moss carpets, and low-poly basalt scatter across the hub. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added capped GPUParticles3D emitters for drifting spores, slow fireflies, and crystal sparkles; ambient tint shifts by biome and particles follow the player. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Rebuilt Riftmaw/Ash Stalker silhouettes with plated bodies, four animated limbs, crests, twin emissive eyes, pulsing chest cores, and a short defeat animation. Replaced flat first-person boxes with layered expedition gauntlets and movement/action bob. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Reworked the shared water shader with deep teal shading, animated caustic highlights, fresnel edge glow, and subtle wave motion for rivers and pools. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Replaced text-only health/food/water numbers with smooth animated segmented bars, icon glyphs, matching cyan/amber/rose accents, and compact percentage readouts. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Replaced the tall text-action column with icon-only mobile controls in a primary thumb arc and compact utility ring; added circular glass styling, tooltips, and press-scale feedback. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Rebuilt the hotbar as four compact icon slots with stack/status counts, rarity-colored borders, selected-slot glow, and synchronized touch/keyboard selection. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added a compact glass quest card with an objective glyph and redesigned the minimap with a rotating sweep ring, range rings, compass ticks, glowing landmarks, and a fixed player marker. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Hid the entire gameplay HUD while the lobby/pause menu is open, added fade transitions, and upgraded the lobby background with slow layered parallax, twinkling stars, aurora bands, and pulsing foreground shards. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added a shared IonCore UI theme with one built-in font family, unified typography sizes, glass panel tokens, corner radii, spacing, and consistent button states. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Added synthesized low-volume UI, confirm, pickup, quest, strike, hit, and footstep cues using cached AudioStreamWAV tones; added mobile-capped footstep dust and resource-harvest sparkles. CI passed import, smoke test, Android APK export, and Windows EXE export.
- 2026-12-06 — Completed the mobile performance pass: disabled native glow on mobile in favor of emissive geometry halos, removed inactive/resource and Cinderfold point lights from mobile, kept weather fog aligned to the locked palette, disabled hidden HUD/lobby redraw processing, and shared the animated water shader across streamed chunks. CI passed import, smoke test, Android APK export, and Windows EXE export.

## KNOWN ISSUES
- The original hub remains a fixed 100×100 handcrafted area; procedural chunks, rivers, and cave entrances currently extend beyond it.
- Cave entrances are visual landmarks with trigger areas; full traversable underground chambers and exit paths remain to be implemented.
- Floating skylands have platform collision but no dedicated lift, glider, or traversal skill yet.
- Existing biome regions are handcrafted and fewer than the requested eight.
- Atmospheric, animated-water, ground-detail, foliage, crystal, weather, procedural ambience, combat feedback, lobby, hotbar, inventory, and minimap changes are automated-code reviewed but await visual confirmation on a physical phone; Compatibility renderer behavior can vary by device. The current crystal glow uses emissive materials and geometry halos as the reliable mobile fallback; native Environment glow may vary by renderer.
- Riftmaw/Ash Stalker visuals now have improved low-poly silhouettes and basic animation, but mob definitions, passive/neutral archetypes, spawn weighting, and full state-machine AI remain TODO.
- No physical Android/Windows device test can be performed from this development environment; user testing is required.
- Do not claim a task is physically tested based only on a successful headless CI run.
