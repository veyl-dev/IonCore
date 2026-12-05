# IonCore Playtest Checklist

Run this checklist in a **private Roblox test experience** before merging or publishing.

## Studio setup

- [ ] Install Roblox Studio and Rojo 7.x.
- [ ] Clone the repository and run `rojo serve` from its root.
- [ ] Connect the Rojo Studio plugin and confirm the project tree.
- [ ] Publish a separate private test experience.
- [ ] Enable Studio API access only for that private test experience when testing DataStores.

## First join

- [ ] Observe the lighting at different times in the cycle and confirm the atmosphere transitions from day to night smoothly.

- [ ] Confirm the player spawns at Wayfarer Arrival.
- [ ] Confirm Shardfall, Murkglass Fen, Cinderfold, and Auralith Canopy are connected by causeways and marked by readable in-world signs.
- [ ] Confirm Ion Tide, basalt fins, resonance spires, Murkglass pools, Cinder vents, and Auralith growths appear.
- [ ] Confirm the HUD displays hunger, thirst, inventory, and crafting controls.
- [ ] Confirm no infinite-yield warnings or missing RemoteEvent/ModuleScript errors appear.

## Gathering and survival

- [ ] Gather each resource type: Driftwood, Basalt Shard, Ion Shard, Vine Fiber, Glowberries, Spring Water, Mireglass, Cinder Ore, and Auralith Bloom.
- [ ] Confirm inventory quantities update and resource nodes respawn after their cooldown.
- [ ] Confirm inventory stack limits are respected.
- [ ] Consume a Field Meal and confirm hunger increases.
- [ ] Drink Spring Water and confirm thirst increases.
- [ ] Allow hunger or thirst to reach zero in a disposable test account and confirm health damage is applied.

## Crafting

- [ ] Gather the required materials for Flint Edge, Ion Lantern, and Field Meal.
- [ ] Craft each recipe and confirm the exact ingredients are deducted.
- [ ] Attempt to craft without enough ingredients and confirm no items are granted.
- [ ] Attempt to exceed an output stack limit and confirm the request is rejected.

## Resonance discovery

- [ ] Carry an Ion Shard and activate Resonance with the HUD button or R key.
- [ ] Confirm nearby rare deposits are highlighted briefly and the Ion Shard is consumed.
- [ ] Confirm a pulse without an Ion Shard is rejected and cooldown prevents rapid repeated pulses.

## Equipment and combat

- [ ] Complete Eira's First Expedition and receive the Ion Lantern.
- [ ] Toggle the Ion Lantern on and off; confirm it follows the character after respawn.
- [ ] Confirm players without an Ion Lantern cannot enable the light.

## Construction

- [ ] Gather enough materials for a Field Foundation, Field Wall, and Ion Beacon.
- [ ] Open Build mode with the HUD button; on desktop, also test the B key.
- [ ] Place each structure on level ground within range.
- [ ] Confirm insufficient materials, excessive distance, steep ground, occupied space, and structure limits are rejected.
- [ ] Remove an owned structure and confirm another player's structure cannot be removed.
- [ ] Confirm structures currently disappear when the server shuts down; persistence is not implemented yet.

## Characters and dialogue

- [ ] Find Eira Venn at the Shardfall arrival camp.
- [ ] Use the Talk prompt and confirm the dialogue panel opens and closes on desktop and mobile.
- [ ] Accept First Expedition, gather 5 Driftwood, 3 Basalt Shards, and 2 Ion Shards, then return to Eira.
- [ ] Confirm turn-in consumes the exact materials, grants one Ion Lantern and two Field Meals, and the first quest stage persists after rejoining.
- [ ] Start the Frontier Survey, gather 2 Mireglass, 2 Cinder Ore, and 2 Auralith Blooms across the three biomes, then return to Eira.
- [ ] Confirm the second turn-in grants five Ion Shards and two Field Meals, and final quest completion persists after rejoining.

## Wildlife

- [ ] Confirm Riftmaw creatures spawn across Shardfall and the three frontier biomes.
- [ ] Confirm they pursue nearby players, damage at close range, and stop pursuing outside aggro range.
- [ ] Craft a Flint Edge, approach a Riftmaw, and use STRIKE (mobile) or F (desktop) to defeat it.
- [ ] Confirm attacks outside melee range do not damage creatures and rapid requests are rate-limited.
- [ ] Confirm a defeated Riftmaw respawns.
- [ ] Test pathfinding around the landmark geometry and resource nodes.

## Multiplayer and devices

- [ ] Test at least two players in one server.
- [ ] Confirm each player's inventory and survival stats remain separate.
- [ ] Confirm one player cannot harvest beyond prompt range or spend another player's inventory.
- [ ] Test mobile touch controls on a real phone.
- [ ] Test desktop keyboard/mouse controls.
- [ ] Check UI clipping at small phone resolutions and wide desktop resolutions.

## Current known limitations

- Building is server-validated but structures are session-only and are not saved.
- The current map has three connected frontier biomes built from part-based landmasses; it is not yet a fully procedural terrain system and the Hollow Meridian is not implemented.
- Riftmaw uses a basic generated rig and simple pursuit/attack behavior; final models, animation, sound, and balancing are pending.
- The game currently has one introductory quest and one NPC; additional quest chains, NPCs, equipment durability, advanced combat, and technology progression remain.
- DataStore session locking, load retries, schema migrations, and cross-server conflict handling are not implemented. Save operations have a limited retry loop.
- No Roblox Studio runtime test or real-device test has been completed by this repository automation.

A checklist item should only be marked complete after it has been observed in Studio or a private published test server.
