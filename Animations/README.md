# Shared procedural animation system

`StickmanVisual.gd` is the shared, resolution-independent character rig. It renders the original black stickman silhouette and neon edge lighting from a fixed set of vector primitives (no runtime textures, imported atlases, skeleton nodes, or per-frame allocations). The same proportions and limb articulation are used for player and enemy rigs; only scale and accent details differ.

`play(state_name)` supports `idle`, `walk`, `run`, `jump`, `landing`, `attack`, `damage`, and `victory`. One-shot actions return to idle; `set_motion(speed, facing)` chooses idle/walk/run continuously. Player movement, attack, and damage already drive the shared rig. Other one-shot poses can be triggered through `RoninPlayer.play_visual_state()`.

Enemy visual archetypes: Alloy (armor plates), Wraith (hood and eyes), Volt (energy bands), Brute (broad armor/gauntlet), and Rift (horn and chest core). Their accent palettes and silhouette marks are data-selected via `enemy_type` 0–4.