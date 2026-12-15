# Neon Ronin

An original offline 2D arena-action game for Android, built with Godot 4 and GDScript. It takes broad inspiration from side-view stick-fighter combat, with original naming, visual treatment, enemy behavior, and implementation.

## Architecture

- `Scenes/`: composition roots for boot/loading, menu, and arena gameplay.
- `Scripts/`: shared game flow, input, and settings utilities.
- `Player/`, `Enemies/`, `Bosses/`: self-contained combat actors and their behaviors.
- `UI/`: menu, HUD, and touch controls.
- `Animations/`, `Effects/`: original procedural visuals. `Scripts/AudioManager.gd` synthesizes offline music and sound effects at runtime; volume settings persist locally.
- `Maps/`: arena scene and stage data.
- `Resources/`: reusable gameplay data, level catalog, upgrade pricing, and customization catalogs.
- `Scenes/Shop.tscn` and `Scenes/Achievements.tscn`: permanent upgrades, cosmetics, wallet, and reward tracking.
- `Abilities/`: modular ability catalog, cooldown/energy controller, and per-ability implementations.
- `SaveSystem/`: versioned offline save/load.

The main scene owns the run state and wave progression; actors communicate through signals rather than reaching into UI. The player uses keyboard/gamepad input on desktop and an on-screen directional pad plus attack button on phones. Combat is fully local/offline. All visual characters and effects are drawn in GDScript, avoiding external branded assets.

## Run and export

Open `project.godot` in a current Godot 4.x release and run. Android export presets, icon assets, and build instructions are in `export_presets.example.cfg`, `Assets/`, `scripts/`, and `ANDROID_DEPLOYMENT.md`. A local Android SDK, matching Godot export templates, and developer-provided release signing credentials are required to generate signed APK/AAB files. The project uses landscape orientation and a 1280×720 logical viewport.

## Controls

- Move: A/D or arrow keys; hold a mobile direction button to run.
- Jump/double jump: W/Up or mobile Jump.
- Attack: Space or mobile Attack; attacks target the nearest enemy in range.
- Abilities: E Energy Blast, Q Energy Wave, C Shadow Clone, R Ultimate Explosion; touch the matching mobile ability button.
- Lightning Dash: Alt or mobile Dash; spends energy and has a cooldown.
- Restart after defeat: use the on-screen button.

## Current scope

Includes a boot/loading screen, 10-level selection and local unlock progression, escalating waves, three phased bosses, health/score/energy/currency HUD, enemy/boss/level/achievement rewards, six permanent stat upgrades, unlockable skins/effects/animation themes, a shop, attack combos, five modular abilities, multi-touch controls, five enemy AI archetypes, and five original arena themes. Android signing and final device testing require a local Godot Android export setup. Audio playback remains unimplemented.