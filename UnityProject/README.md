# SURVIVAL WORLD — Unity starter scaffold

This folder is the beginning of the Unity implementation. The legacy Godot prototype is intentionally retained and must not be deleted.

## Setup

1. Install a supported Unity 6 LTS Editor through Unity Hub.
2. Include Android Build Support, Android SDK & NDK Tools, and OpenJDK if Android builds are required.
3. In Unity Hub, choose **Add** and select this `UnityProject` folder.
4. Let Unity import and compile scripts.
5. Use **Survival World → Build Starter Scene** from the Unity Editor menu.
6. Open `Assets/Scenes/SurvivalWorld.unity` and press Play.

Official Android setup requires Android Build Support plus SDK, NDK, and JDK/OpenJDK components: https://developer.android.com/games/engines/unity/unity-on-android

## Included source

- Third-person survivor controller and follow camera.
- Basic health, hunger, and thirst simulation.
- Minimal inventory counters and raycast resource pickup.
- Editor scene builder that creates a primitive forest test area and starter resources.

## Honest status

This is a source scaffold only. It has not yet been opened, compiled, played, or exported in the Unity Editor. Primitive geometry is temporary greybox content, not final art. There is no production terrain, mobile touch interface, save/load, multiplayer, finished character rig, or Windows/Android build yet.

The starter controller uses Unity's legacy Input Manager axes to keep the initial scaffold dependency-light. Before production, migrate input to Unity's Input System and add platform-specific controls.

## Next milestones

1. Verify the project opens and compiles in the selected Unity 6 LTS editor.
2. Replace primitive forest/player placeholders with properly licensed assets.
3. Add terrain, streaming, interaction prompts, inventory UI, and mobile controls.
4. Add persistence, wildlife AI, crafting/building, and profiling.
5. Design multiplayer only after the single-player vertical slice is stable.
