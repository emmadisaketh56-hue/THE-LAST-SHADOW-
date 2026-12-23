# THE LAST SHADOW

A cross-platform 3D action-adventure game project built with **Godot 4**, targeting Android and Windows.

## Current milestone — playable foundation

The repository now contains:
- Godot 4 project configuration
- Third-person player scene and controller
- WASD movement, sprinting and jumping
- Mouse-look third-person camera
- Procedurally created 3D test arena, lighting and HUD
- Git ignore rules for generated and build files

## Controls

| Action | Control |
|---|---|
| Move | W / A / S / D |
| Sprint | Shift |
| Jump | Space |
| Camera | Mouse |
| Release mouse | Escape |
| Capture mouse | Click in game window |

## Open the project

1. Install Godot 4.3 or a compatible newer Godot 4 release.
2. Clone or download this repository.
3. Open the folder containing `project.godot` in Godot.
4. Press **F5** to run the project.

## Structure

- `project.godot` — project configuration
- `scenes/main.tscn` — prototype entry scene
- `scenes/player.tscn` — player and camera scene
- `scripts/main.gd` — arena, environment, input and HUD setup
- `scripts/player_controller.gd` — movement, jumping and camera control

## Next development milestones

- Android touch controls and Windows input refinement
- Combat, enemies, inventory and missions
- Supabase authentication and cloud saves
- Nakama Co-op/PvP multiplayer (target: 16 players per match)
- Open-world streaming and optimization
- Android APK and Windows EXE export pipelines

Multiplayer, backend services and release builds are planned work; they are not yet included in this prototype.

## Security

Never commit passwords, private keys, Supabase service-role keys, signing keys or production credentials. Use secure environment/deployment secrets for sensitive configuration.
