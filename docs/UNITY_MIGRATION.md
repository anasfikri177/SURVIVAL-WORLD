# SURVIVAL WORLD — Unity Migration Plan

## Decision

The project is moving from Godot to **Unity** as its primary game engine. The existing Godot prototype is retained in this repository as a read-only reference until the Unity version replaces its functionality.

## Important migration rule

Godot scenes, GDScript, shaders, and project settings are not directly executable in Unity. Features must be rebuilt in Unity (C# and Unity assets). Do not delete the Godot files during migration.

## Target platforms

- Windows PC
- Android
- Shared gameplay design, with platform-specific input and performance settings

## Migration phases

1. **Environment and project foundation**
   - Install Unity Hub and a supported Unity Editor release.
   - Add Windows Build Support and Android Build Support (SDK/NDK and OpenJDK through Unity Hub).
   - Create a clean Unity 3D project and verify that an empty scene runs.
2. **Playable vertical slice**
   - Third-person survivor controller, camera, ground, forest test area.
   - Keyboard/mouse controls and a basic Android touch-control layer.
   - Health, hunger, thirst, resource collection, and simple HUD.
3. **World and survival**
   - Terrain, forest placement, river, weather, day/night, wildlife.
   - Inventory, crafting, mining, food, shelter building.
4. **Character and content**
   - Import properly licensed models and textures.
   - Rig and animate the survivor; integrate Mixamo animations where compatible.
   - Add audio with verified usage licenses.
5. **Production systems**
   - Save/load, settings, optimization, testing, and later multiplayer architecture.
6. **Build validation**
   - Produce and test Windows and Android builds on target devices.

## Current status

- Engine decision: Unity approved.
- Godot prototype: retained as legacy reference.
- Unity project: not yet created.
- Feature port: not yet started.
- Windows/Android builds: not yet produced or tested.

## Asset licensing

Check each model, animation, texture, and sound license before shipping. “Free download” does not automatically mean unrestricted commercial use or redistribution.
