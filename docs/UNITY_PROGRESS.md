# SURVIVAL WORLD — Unity implementation log

## Current repository milestone

The Unity source scaffold now contains:

- Third-person movement relative to camera direction, with sprint and jump.
- Orbit camera with right-mouse look and a sphere-cast camera obstruction check.
- Health, hunger, and thirst simulation.
- Basic inventory counts and raycast-based resource pickup.
- On-screen prototype HUD for survival meters, controls, and backpack counts.
- An Editor scene builder that creates a repeatable forest greybox, player, camera, directional light, and three starter resource nodes.
- A setup README describing the Unity project import and first-scene generation.

## How to generate the greybox scene

In the Unity Editor, open the `UnityProject` folder as a project, wait for script compilation, then run:

`Survival World > Build Starter Scene`

The builder saves `Assets/Scenes/SurvivalWorld.unity`.

## Controls in this milestone

- WASD: move relative to camera
- Left Shift: sprint
- Space: jump
- Hold right mouse button: orbit camera
- Escape: unlock cursor
- E: collect the resource under the camera reticle

## Verification status

These are source changes committed to GitHub. They have **not** been compiled or executed in Unity in this environment. The generated scene is created only when the Editor menu command is run. Primitive geometry is temporary greybox art, not production assets.

## Known next work

1. Verify compile and play mode in the installed Unity 6 LTS editor.
2. Add a proper Input System action asset and mobile touch controls.
3. Replace the capsule and primitive trees with licensed, optimized assets.
4. Add resource prompts, interaction feedback, inventory UI, and save/load.
5. Add terrain shaping, streaming, water, weather, and wildlife.
6. Profile Windows and Android separately before increasing world scale.

## Interaction milestone

- Added a player-centered interaction raycast with a contextual collection prompt.
- Resource colliders are resolved through parent objects, so child collider layouts are supported.
- Resource collection is now triggered by the player interactor rather than every resource polling keyboard input.
- Berry pickup restores a small amount of hunger as well as adding berries to the backpack.
- Inventory now rejects invalid additions and supports safe item removal.
- The generated starter scene now attaches the interaction component to the survivor.

This remains uncompiled and untested in the Unity Editor; play-mode validation is still required.

## Persistence and crafting milestone

- Added inventory snapshot/restore support for local save data.
- Added a versioned JSON save file under Unity's persistent data directory.
- Save/load controls: F5 saves and F9 loads; saved progress loads automatically on startup.
- Added periodic autosave and save hooks when the application pauses or quits.
- Added prototype recipes: C crafts a Campfire Kit (5 Wood + 3 Stone); B crafts a Bandage (3 Berries).
- Updated the HUD with collection and crafting control hints.
- Wired save and crafting components into the generated starter scene.

### Scope and verification

The save file currently stores health, hunger, thirst, and inventory only. It does not persist resource depletion or world/base state. Crafting produces inventory items only; placeable campfires and bandage-use behavior are not implemented yet. Files were committed and fetched from GitHub to verify repository contents, but Unity compilation and play-mode testing have not been performed.
