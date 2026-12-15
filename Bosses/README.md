# Original boss encounters

`BossBase.gd` extends the shared enemy combat contract and adds phase thresholds, a boss-specific health/phase signal, dramatic defeat sequencing, and boss projectile helpers. Every boss has three health phases (above 65%, 30–65%, below 30%). Boss scenes are kept separate from wave enemies and loaded by the level catalog.

- **Neon Warden** — level 3: maintains mid-range and escalates from aimed bolts to spread volleys; close-range pulse attacks in its final phase.
- **Rift Behemoth** — level 6: slow heavy approach, telegraphed ground slams, then charging attacks and double slams in phase three.
- **Eclipse Sovereign** — level 9 and final level: relocates around the player, then fires increasingly wide projectile volleys.

Boss silhouettes, accents, phase poses, and attack patterns are distinct. Boss damage drives a separate HUD health bar. Defeating a boss contributes to wave/level completion; completing a level triggers the player victory pose and reward/unlock sequence.