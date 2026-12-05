# IonCore — World & Gameplay Direction

## High concept

IonCore is a third-person survival-adventure on **Veyra**, a planet whose natural energy lattice shattered during an event known as **The First Surge**. The player is a Wayfarer: a customizable expedition survivor who wakes near Shardfall with a damaged navigation core and a mysterious signal pulsing beneath the ground.

The fantasy is not simply to gather and build. It is to **read, tune, and reshape a strange world**. Ion energy is both a resource and a tool for exploration.

## Signature mechanic: Resonance

Wayfarers carry a damaged device called the **Resonator**. The starter implementation is a server-validated pulse: it consumes one Ion Shard and briefly highlights nearby rare deposits. The broader system is intended to grow into a frequency-tuning tool. It can be tuned to nearby Ion frequencies to:

- Reveal hidden deposits and traces left by ancient machines.
- Stabilize short-lived energy bridges and traversal paths.
- Activate dormant structures.
- Later, redirect energy into player-built devices and defenses.

Resonance should create choices: spend a charge to reveal a route, save it to power a shelter, or risk entering an unstable zone without it.

## World regions

1. **Shardfall Shelf** — the starter coast: basalt shelves, Driftwood groves, Glowberry clusters, and shallow Ion Tide pools.
2. **Murkglass Fen** — reflective wetlands with fog, conductive reeds, and ambush predators.
3. **The Cinderfold** — wind-carved volcanic terraces, heat vents, and rare mineral seams.
4. **Auralith Canopy** — towering luminous growths and suspended root networks.
5. **The Hollow Meridian** — a deep subterranean ruin network where the First Surge began.

The current starter map connects Shardfall, Murkglass Fen, Cinderfold, and Auralith Canopy with causeways. Mireglass, Cinder Ore, and Auralith Bloom are region-specific resources. Each region is a first-pass flat landmass; terrain sculpting, region hazards, and story discoveries remain future work.

## Original characters

- **Eira Venn — The Cartographer:** a patient field scientist who maps safe paths and teaches the player to interpret Resonance echoes.
- **Orin Kade — The Salvager:** a resourceful mechanic who turns wreckage into practical tools and challenges the player's assumptions about the old civilization.
- **Sable-9 — The Survey Companion:** a damaged hovering survey drone with incomplete memory banks; its recovered logs reveal the planet's history.
- **The Warden of Glass — The Silent Sentinel:** a mysterious ancient guardian encountered near major lattice sites. Its purpose is unclear; it reacts to Resonance rather than speech.

Eira Venn is present in the starter region as a simple generated NPC with a talk prompt, introductory dialogue, and a saved two-part expedition questline: the First Expedition in Shardfall and a Frontier Survey requiring samples from Murkglass Fen, Cinderfold, and Auralith Canopy. The other characters remain design targets and are not yet implemented.

## Original wildlife

- **Morrow Stag:** a shy, long-legged grazer with translucent antler structures that glow during storms.
- **Glassback:** a low, plated scavenger that curls into a reflective shell when threatened.
- **Riftmaw:** a territorial predator drawn to strong Resonance pulses.
- **Lumen Mite:** a harmless colony creature that gathers around Ion-rich surfaces and can indicate nearby deposits.

Creature behavior should be readable and fair: warning cues, clear threat ranges, and escape opportunities matter more than surprise damage.

## Core gameplay loop

1. Scout a landmark and use Resonance to read the area.
2. Gather local materials while managing hunger, thirst, and environmental danger.
3. Return to a safe camp or establish a temporary field shelter.
4. Craft or upgrade tools, lighting, storage, and traversal equipment.
5. Explore a deeper route, discover a story fragment, and unlock the next region.

## Progression

Progression is based on **field knowledge and technology**, not only a level number:

- **Survival tier:** reliable food, tools, and shelter.
- **Expedition tier:** improved Resonator, lighting, storage, and hazard protection.
- **Lattice tier:** energy routing, advanced structures, and new traversal options.
- **Frontier tier:** region-scale discoveries and late-game expedition equipment.

## Visual and audio identity

- Shape language: broken arches, asymmetric crystal growths, layered basalt, and practical expedition gear.
- Palette: deep slate, muted mineral greens, pale fog, and controlled cyan/teal Ion light. Each biome gets its own accent.
- UI: compact expedition instrumentation, clear icon silhouettes, strong contrast, and touch-friendly controls.
- Audio: wind through mineral formations, soft resonant pulses near deposits, distinct creature warning calls, and restrained musical themes.

Avoid copying Minecraft's block shapes, textures, crafting presentation, mobs, UI, names, or progression structure. The inspiration is the broad freedom of a survival sandbox; IonCore's expression must remain its own.

## Release sequence

1. **Vertical slice:** Shardfall, gathering, survival, crafting, basic building, one friendly NPC, one hostile creature, save/load.
2. **Closed alpha:** second biome, Resonance puzzle, equipment progression, multiplayer tests, analytics and moderation.
3. **Open beta:** expanded regions, quests, creature ecosystem, optimization, accessibility and device testing.
4. **Launch:** content-complete progression, reliable persistence, exploit review, support and live-operations plan.
