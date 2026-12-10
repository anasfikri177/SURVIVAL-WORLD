# SURVIVAL WORLD — Visual Fidelity Standard

This document defines the required workflow for turning approved reference images into real in-game assets. A concept image is never treated as proof that an asset exists in the game.

## Non-negotiable rule

The shipped in-game result must match the approved reference as closely as technically possible. Do not substitute a primitive, recolor, or loosely similar object and call it a match. If an asset is still a placeholder, label it as a placeholder in the project and in release notes.

## Reference-to-game pipeline

1. **Lock the reference** — keep the exact approved image, identify the subject, camera angle, proportions, silhouette, colors, materials, wear, and lighting.
2. **Create the asset** — produce a real 3D model for characters, clothing, weapons, vehicles, props, and environment pieces. Use PBR texture maps where appropriate (base color, normal, roughness, metallic, and ambient occlusion).
3. **Import to Godot** — prefer glTF 2.0 / GLB for 3D assets. Keep source files and exported game-ready files organized by category.
4. **Match the presentation** — reproduce the reference camera, framing, lighting, time of day, and environment before judging visual similarity.
5. **Validate in-engine** — compare a Godot screenshot with the approved reference. Check silhouette, proportions, color, materials, details, scale, and animation.
6. **Approve or revise** — do not mark the asset complete until the comparison passes. Record any remaining differences.

## Asset folder convention

- `assets/characters/` — character meshes, skeletons, clothing, and animations.
- `assets/weapons/` — weapon meshes, materials, and animations.
- `assets/environment/vegetation/` — trees, grass, shrubs, and ground plants.
- `assets/environment/terrain/` — terrain materials, rocks, cliffs, and ground details.
- `assets/environment/water/` — water meshes, shaders, and shoreline assets.
- `assets/vehicles/` — vehicle meshes, interiors, and materials.
- `assets/ui/` — interface textures, icons, and typography.
- `references/approved/` — approved visual references and comparison notes (only when the source files are available and licensing permits storing them).

## Quality gates

- **Character:** recognizable matching silhouette, correct body proportions, actual clothing geometry, correct fabric/leather/metal materials, and matching equipment placement.
- **Environment:** matching vegetation species and shapes, terrain profile, rock formations, water appearance, atmosphere, and lighting.
- **Weapons and props:** correct dimensions, silhouette, attachments, surface finish, and wear.
- **UI:** matching layout, spacing, iconography, typography, colors, and readable scaling on desktop and mobile.
- **Performance:** create appropriate LODs and texture sizes; provide a mobile quality tier without silently changing the approved art direction.

## Current prototype status

The current repository still uses procedural primitive geometry for the player, foliage, distant mountains, river surface, and several props. The player now has three selectable procedural hair silhouettes and a separately toggleable field cap, while the three outfit presets still change material colors rather than separate modeled outfits. These are customization prototypes, not reference-matched final assets.

No approved source reference files or production 3D asset pack are currently stored in this repository. Exact visual matching therefore cannot honestly be claimed yet. The Godot project must be run and screenshots captured before any in-engine match can be approved.

## Completion checklist

- [ ] Approved reference image is available and its usage rights are clear.
- [ ] Real game-ready asset is committed in the correct `assets/` folder.
- [ ] Materials and textures are included.
- [ ] Asset is imported and displayed in the intended Godot scene.
- [ ] In-engine screenshot is compared against the reference.
- [ ] Remaining differences are fixed or explicitly documented.
- [ ] Desktop and mobile performance are checked.
