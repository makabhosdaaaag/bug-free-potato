from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
ROSTER = {
    "BasicShadow.gd": 0,
    "FastShadow.gd": 1,
    "HeavyShadow.gd": 2,
    "RangedEnergy.gd": 3,
    "EliteShadow.gd": 4,
}


class EnemyRosterSmokeTest(unittest.TestCase):
    def test_five_concrete_enemy_classes_extend_shared_ai(self):
        for filename, enemy_type in ROSTER.items():
            with self.subTest(enemy=filename):
                source = (ROOT / "Enemies" / filename).read_text()
                self.assertIn('extends "res://Enemies/Grunt.gd"', source)
                self.assertRegex(source, r"enemy_type\s*=\s*%d\b" % enemy_type)
                self.assertIn("super._ready()", source)

    def test_wave_director_registers_all_roster_scripts(self):
        source = (ROOT / "Scenes" / "Game.gd").read_text()
        for filename in ROSTER:
            self.assertIn('res://Enemies/%s' % filename, source)
        self.assertIn("WAVE_BREAK_DURATION := 4.0", source)
        self.assertIn("difficulty_level = level_number + wave - 1", source)
        self.assertIn("_spawn_position", source)
        self.assertIn("ENEMIES LEFT", source)

    def test_shared_ai_contains_ranged_and_crowd_collision_contracts(self):
        source = (ROOT / "Enemies" / "Grunt.gd").read_text()
        self.assertEqual(len(re.findall(r'\{"health":', source)), 5)
        self.assertIn("_fire_energy_bolt()", source)
        self.assertIn("collision_mask = 1 | 2 | 4", source)
        self.assertIn("func _defeat()", source)
        self.assertIn("hit_stun", source)
        self.assertTrue((ROOT / "Enemies" / "EnemyEnergyBolt.gd").is_file())


if __name__ == "__main__":
    unittest.main()
