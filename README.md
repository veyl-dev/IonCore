# IonCore

**Beyond the Fracture.**  
An original Roblox survival-adventure project for mobile and PC.

IonCore takes place on a fractured alien world where explorers called Wayfarers scavenge ancient materials, manage survival needs, craft field technology, and uncover the source of a planet-wide energy collapse. The game is designed around its own setting, resources, technology, creatures, and visual identity.

## Repository structure

```text
IonCore/
├── default.project.json
├── docs/
│   ├── DESIGN_PILLARS.md
│   └── PLAYTEST_CHECKLIST.md
├── src/
│   ├── client/
│   │   └── IonCore.client.lua
│   ├── server/
│   │   ├── BuildService.server.lua
│   │   ├── CombatService.server.lua
│   │   ├── DayNightCycle.server.lua
│   │   ├── GameServer.server.lua
│   │   ├── LanternService.server.lua
│   │   ├── NPCService.server.lua
│   │   ├── ResonanceService.server.lua
│   │   ├── WildlifeService.server.lua
│   │   └── WorldBootstrap.server.lua
│   └── shared/
│       └── GameConfig.lua
└── README.md
```

## Current playable foundation

- Connected open-world starter map with Shardfall, Murkglass Fen, Cinderfold, and Auralith Canopy, joined by causeways, marked with in-world region signs, and featuring region-specific resources.
- Nine harvestable resource types: Driftwood, Basalt Shards, Ion Shards, Vine Fiber, Glowberries, Spring Water, Mireglass, Cinder Ore, and Auralith Bloom.
- Server-authoritative harvesting with distance checks, cooldowns, and node respawn.
- Stack-limited player inventory and three validated crafting recipes: Flint Edge, Ion Lantern, and Field Meal.
- Food and water consumption, hunger/thirst drain, and health damage when either survival stat reaches zero.
- DataStore-backed inventory and survival-state saving.
- Basic server-validated construction: Field Foundations, Field Walls, and Ion Beacons, with ownership checks and removal.
- Basic Flint Edge melee combat against Riftmaw, with server-side range and cooldown checks.
- Equippable Ion Lantern with a server-controlled cyan light source.
- Signature Resonance pulse that consumes an Ion Shard and briefly highlights nearby rare deposits.
- Basic Riftmaw wildlife with aggro, pathfinding pursuit, attacks, death, and respawning.
- Eira Venn, the original cartographer NPC, with an in-world talk prompt, responsive dialogue, and a saved two-part expedition questline with regional sample turn-ins and rewards.
- Responsive starter HUD and touch/desktop build controls.
- Rojo project mapping for syncing the source into Roblox Studio.

## Requirements

- Roblox Studio.
- [Rojo](https://rojo.space/) 7.x.
- A Roblox experience owned by the account that will publish the game.

## Run locally

1. Clone this repository.
2. Install Rojo 7.x.
3. In the repository root, run `rojo serve`.
4. Open Roblox Studio and connect the Rojo plugin to the local server.
5. Confirm the project tree is synced, then use **Play** to test.
6. To test persistence, publish the experience to Roblox and enable **Game Settings → Security → Enable Studio Access to API Services** in a separate test experience. Never use live production player data for Studio experiments.

You can also build a place file with:

```bash
rojo build -o IonCore.rbxl
```

## Important production checklist

This repository is an actively developed playable foundation, **not yet a finished or production-certified game**. Before public release, the project still needs:

- Real-device testing on low-end Android, iOS, and desktop hardware.
- Multiplayer and server-load testing.
- DataStore load retries, session locking, schema migrations, and cross-server conflict tests.
- Persistent player-built structures and a full plot/base system.
- Deeper biome content and hazards, expanded equipment, additional quest chains and NPCs, and technology progression.
- Final creature models, animations, audio, VFX, and balancing.
- Comprehensive exploit testing and rate limits for every remote action.
- Accessibility, onboarding, audio, VFX, final environment art, and performance profiling.
- Automated Luau linting and repeatable Studio integration tests.

Basic building and wildlife systems are now present, but structures are session-only and the game is not content-complete. Follow [the playtest checklist](docs/PLAYTEST_CHECKLIST.md). Do not treat a successful Rojo sync as proof that the game is bug-free. Test all gameplay in Roblox Studio and a private published test experience before release.

## Design pillars

1. **Explore the unknown** — unusual biomes, landmarks, ruins, and discoveries.
2. **Survive through preparation** — resources, food, shelter, and equipment.
3. **Build with Ion technology** — technology should change how players interact with the world.
4. **Discover a living world** — original creatures, environmental storytelling, and world events.
5. **Play anywhere** — readable interfaces and comfortable controls on touch and desktop.

## Original world vocabulary

- **Wayfarers** — the explorers who travel the fractured planet.
- **Shardfall** — the first explorable region.
- **Ion Shards** — unstable energy-bearing crystals.
- **Ion Tide** — the luminous energy-rich waters surrounding the shelf.
- **Flint Edge** — an early survival tool.
- **Ion Lantern** — a portable light powered by condensed Ion energy.

## License

No license has been selected yet. All original game assets and code should remain in this repository until a project license is chosen.
