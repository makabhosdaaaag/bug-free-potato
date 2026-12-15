# Enemy roster and AI

`Grunt.gd` is the shared CharacterBody2D combat/AI base. It detects and reacquires the player on a 0.22-second cadence, handles gravity/platforms, attacks, hit-stun, knockback, defeat/fade, and collision-layer separation. Archetype brains only update their horizontal intent; physical collisions keep enemies from occupying the same space. `difficulty_level` increases health/damage and lightly scales movement speed/attack cadence.

| Script | Role | Signature behavior |
|---|---|---|
| `BasicShadow.gd` | Basic melee | Balanced chase and close strike |
| `FastShadow.gd` | Skirmisher | High speed and timed short burst |
| `HeavyShadow.gd` | Tank | High health/damage; reduced knockback |
| `RangedEnergy.gd` | Zoner | Keeps a firing distance, retreats if crowded, launches aimed bolts |
| `EliteShadow.gd` | Elite | Quick melee and periodic high-speed lunge |

`Game.gd` selects concrete roster scripts per wave, spawns from alternating sides, increases difficulty, and tracks queued plus active enemies. Defeated enemies play a brief fade before freeing; the wave director waits for a four-second between-wave break before spawning the next wave.