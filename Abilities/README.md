# Modular ability system

`AbilitySystem.gd` registers every script that extends `AbilityBase.gd`; adding a skill is a new script plus one catalog entry. Ability implementation is separate from input, HUD, and actor movement. Successful casts consume energy, start their own cooldown and emit a UI signal. `RoninPlayer.upgrade_ability(id, level)` sets levels 1–5; power scales by 22% per level, with individual abilities also scaling radius, duration, or dash damage. The current combat API exposes upgrades for a progression screen/reward system to call.

- **Energy Blast** (`E` / BLAST): 16 energy, 1.1s cooldown; fast homing-direction projectile, hit sparks and knockback.
- **Energy Wave** (`Q` / WAVE): 27 energy, 5s cooldown; expanding circular wave and radial knockback.
- **Lightning Dash** (`Alt` / DASH): 12 energy, 1.25s cooldown; rapid burst, neon trail, one damaging hit per enemy per dash.
- **Shadow Clone** (`C` / CLONE): 32 energy, 8s cooldown; temporary violet duplicate that follows with a timed extra strike.
- **Ultimate Explosion** (`R` / ULT): 65 energy, 18s cooldown; large radial damage and a layered expanding energy blast.

The meter starts full, regenerates slowly, and also gains energy when enemies are hit or defeated. Five-level baseline costs/cooldowns are also listed in `Resources/ability_progression.json`.