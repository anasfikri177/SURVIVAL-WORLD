# SURVIVAL WORLD

A 3D open-world survival game prototype built with **Godot 4**.

## Current prototype

- Procedurally assembled starter forest with layered multi-cluster canopies, tapered trunks, exposed roots, raised bark ridges, varied foliage colors, atmospheric fog, and a filmic tone map.
- Instanced forest-floor detail: 1,800 grass blades and 95 shrub instances.
- Rain puddle visuals and wet-ground appearance during rain and storms.
- Animated wind shader gently sways tree crowns, grass, and shrubs.
- Dynamic weather prototype: clear skies, fog, rain, and storm flashes.
- Procedural rolling terrain with generated triangle mesh and matching collision.
- Layered faceted mountain silhouettes with irregular rocky shoulders, three optimized multimesh layers of boulders, stones, and pebbles, forest-floor leaf litter, fern-like plants, and fallen logs, a procedurally curved variable-width river with animated shader water, rocky banks, and submerged shallows stones, plus an explorable cave entrance with glowing ore collectibles.
- A continuous day/night lighting cycle.
- Third-person camera with first-person toggle.
- Basic WASD movement and jumping.
- Collectible wood, stone, and cave ore resources.
- Starter crafting: make a mining pickaxe from 2 wood, 3 stone, and 2 ore.
- Mineable cave ore veins: strike each deposit three times with the pickaxe to obtain 2 ore.
- Craftable stone spear: costs 3 wood, 2 stone, and 1 ore; increases hunting damage from 1 to 2.
- Five-slot keyboard quickbar: select resources with keys 1–5 and use selected berries or raw meat with R.
- Inventory bag panel (I) showing resource counts, food, crafted equipment, and the active quickbar slot.
- Enhanced procedural survivor character with a field cap and brim, visible facial features, neck gaiter, layered chest webbing, reinforced vest seams, shoulder and hip pouches, backpack attachments, knee guards, detailed boot soles, glove cuffs, articulated limbs, and a lightweight walk cycle. Locomotion now adds subtle upper-body counter-swing, idle breathing, and camera step-bob while keeping the collision body stable. This remains a procedural prototype mesh, not a scanned or rigged production character.
- Three visual outfit color presets (traveler, forest camouflage, desert survivor), cycled with G; these are material variations, not separate modeled clothing sets.
- Initial appearance controls: H cycles three procedural hair silhouettes, and N toggles the field cap independently. These are prototype geometry options, not a full character creator.
- Health, hunger, and thirst meters.
- Collectible berries and raw meat.
- Basic wildlife: wandering deer that flee from the player.
- Basic hunting with F and eating with Q.
- Basic shelter construction (cost: 6 wood + 4 stone).
- Desktop keyboard and mouse controls, plus an initial Android touch HUD with hold-to-move directional pads, touch camera drag, jump, collect, attack, and inventory buttons.

## Visual fidelity standard

- Approved reference images must be converted into real game assets and validated in Godot; concept images are not evidence of implementation.
- See [docs/VISUAL_FIDELITY.md](docs/VISUAL_FIDELITY.md) for the reference-to-game pipeline, asset folder conventions, quality gates, and current placeholder status.

## Requirements

- Godot Engine 4.3 or newer.
- No external assets or paid plugins are required for this first prototype.

## Run

1. Download or clone this repository.
2. Open Godot Engine.
3. Import the folder containing `project.godot`.
4. Run the main scene (F6) or project (F5).

## Controls

| Key | Action |
|---|---|
| W A S D | Move |
| Space / mobile Jump button | Jump |
| Mouse / touch drag | Look around |
| V | Toggle first/third person |
| E | Collect nearby resources |
| C | Craft a mining pickaxe (2 wood + 3 stone + 2 ore) |
| M | Mine a targeted cave ore vein (requires pickaxe) |
| X | Craft a stone spear (3 wood + 2 stone + 1 ore) |
| 1–5 | Select one of the five quickbar inventory slots |
| R | Use the selected food item (berries or raw meat) |
| I | Open/close the inventory bag panel |
| G | Cycle the character's three visual outfit presets |
| H | Cycle the three procedural hairstyles |
| N | Toggle the field cap on/off |
| F | Hit nearby wildlife |
| Q | Eat collected food |
| B | Build a basic shelter (6 wood + 4 stone) |
| Esc | Release/capture mouse |

## Roadmap

1. Prototype: forest, player, resources, survival basics.
2. Alpha: crafting, shelter building, wildlife, combat, multiplayer tests.
3. Release: larger world, persistent servers, Windows and Android builds.

 > Trees, grass, and shrubs are procedural prototype geometry, not scanned or hand-authored production foliage assets. The river is a curved visual water surface with animated shader detail; it still has no swimming, current simulation, or water physics. The distant mountains are visual skyline elements. The terrain is a first procedural heightfield-style mesh, not a sculpted AAA landscape. The day/night cycle is an early lighting prototype. Wildlife, hunting, and food are early prototypes; raw meat is intentionally unsafe to eat. The shelter is currently a visual prototype without full collision/build-placement validation. This repository contains source files only; a playable exported build has not yet been produced or tested.
