# Browser build — SURVIVAL WORLD

The `web/` folder contains a standalone WebGL browser prototype. It does not require Unity, Godot, a local editor, or a local install.

## Run / host

Serve the repository's `web/` directory as a static website. The game uses Three.js from jsDelivr as an ES module and Google Fonts for typography, so the first load requires an internet connection.

A static host such as GitHub Pages or Vercel can serve these files. No backend is required for this single-player prototype.

## Included in this vertical slice

- Procedural 3D forest, rolling noise-based terrain, mountains, river, rocks, and resource pickups.
- Basic tree/rock movement blocking and terrain-aware resource pickup distances.
- Ambient deer with simple roaming and flee behavior.
- Third-person camera with a first-person toggle.
- Keyboard/mouse movement and mobile touch movement/look controls.
- Health, hunger, thirst, day/night clock.
- Resource collection, starter inventory, and campfire-kit crafting.
- Responsive HUD and local in-memory session state.

## Controls

- WASD / arrow keys: move
- Shift: sprint
- Mouse movement after clicking the game: look around
- Touch: drag the right side of the screen to look; directional pad to move
- E: collect nearby resources
- I: backpack
- C: craft campfire kit
- V: switch first/third person
- Space: jump

## Current limitations

This is an early browser vertical slice, not the complete planned game. It has no multiplayer, server persistence, authored production-grade assets, advanced terrain collision, hunting/combat, or installable native Android/Windows package. The terrain is a lightweight deterministic height field; it is not a full terrain-editing or streaming system. Resource and player state currently resets when the page is refreshed. The app has not yet been verified on a live static host or tested across physical devices.
