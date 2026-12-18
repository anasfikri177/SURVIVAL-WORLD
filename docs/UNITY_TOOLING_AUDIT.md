# SURVIVAL WORLD — Unity Tooling Compatibility Audit

Date: 2026-12-18
Target engine: Unity 6 LTS (6000.x)
Target platforms: Windows and Android

## Purpose

Evaluate the ten tools mentioned in the Godot + Claude Code reel for use in the approved Unity project. A popular open-source repository is not automatically a Unity plugin. We will prefer maintained, documented, platform-compatible tools and avoid adding native dependencies before the first playable build.

## Decision summary

| Reel tool | Unity 6 decision | Reason / replacement |
|---|---|---|
| Jolt Physics | Defer; do not make a core dependency yet | The original Jolt engine is a C++ library, not a drop-in Unity package. seep/JoltPhysicsUnity provides Unity bindings but describes itself as work in progress and is not published on a registry. Start with Unity PhysX; evaluate Jolt bindings later in an isolated branch after Windows and Android native builds are proven. |
| Terrain3D | Do not port | Terrain3D is a Godot 4 GDExtension. Use Unity Terrain + Terrain Tools for the first landscape, then add custom chunk streaming/LOD only when profiling proves it necessary. |
| Effekseer | Candidate; evaluate after vertical slice | EffekseerForUnity is an actual Unity runtime plugin. Check current Unity 6 support, Android renderer compatibility, license, and package maintenance before adoption. Use Unity Particle System/VFX Graph initially. |
| Voxel Tools | Do not port | The cited Voxel Tools is a Godot C++ module/extension. Voxel destruction is not required for the first playable slice; design destructible props as a later isolated feature. |
| Recast Navigation | Use Unity AI Navigation first | Recast/Detour is a native navigation toolkit, but Unity's AI Navigation package already supplies NavMesh surfaces, runtime baking, obstacles, and links. Consider direct Recast integration only if profiling or crowd requirements justify native complexity. |
| Material Maker | Approved as an optional authoring tool | It exports PBR textures and Unity materials. Use it to create source assets; generated materials/textures must be checked in Unity's chosen render pipeline and optimized for Android. |
| ozz-animation | Defer | ozz is a low-level C++ animation runtime/toolchain, not a ready-made Unity Animator replacement. Use Unity Animator/Mecanim and Animation Rigging for the first character pipeline. Revisit only after measurable animation performance needs. |
| meshoptimizer | Optional offline pipeline only | The core library is C/C++; avoid adding runtime native bindings initially. Evaluate gltfpack or a verified Unity-compatible mesh simplification tool in the asset-import pipeline, with visual and animation regression checks. |
| FastNoise2 | Defer native binding | FastNoise2 is a C++ SIMD library. A Unity binding exists but is a small, low-activity fork; do not make it a dependency. Start with deterministic C# noise and Unity Mathematics/Burst where suitable. |
| The Forge | Do not integrate into Unity | The Forge is a cross-platform rendering/framework layer for building or extending engines, not a normal Unity rendering plugin. Use Unity URP for the shared Windows/Android baseline; consider HDRP only for a separate high-end PC target if scope and hardware justify it. |

## Initial approved stack

1. Unity 6 LTS with URP as the cross-platform render pipeline.
2. Unity Terrain and Terrain Tools for terrain authoring.
3. Unity AI Navigation for enemy and wildlife pathfinding.
4. Unity PhysX for player, props, and vehicle prototype physics.
5. Unity Animator/Mecanim; Animation Rigging only where needed.
6. Unity Particle System initially; evaluate Effekseer later.
7. Material Maker for optional PBR asset authoring and export.
8. C# deterministic procedural generation first; profile before adding native noise libraries.
9. Asset import optimization and LODs before custom meshoptimizer integration.

## Integration gates

No third-party runtime dependency is added to the main project until all applicable checks pass:

- Unity 6 LTS compatibility is demonstrated in a clean sample project.
- Windows and Android builds both compile and run.
- ARM64 Android support and the chosen graphics API are verified for native plugins.
- License and attribution requirements are recorded.
- Repository activity, releases, known issues, and security posture are reviewed.
- Performance is measured against the built-in Unity alternative.
- A removal/fallback path exists; experimental dependencies stay isolated.

## Project status

This document is an engineering decision record, not evidence that Unity has been installed or that any package has been integrated or tested. The Unity project and first vertical slice still need to be created and run in the Unity Editor.
