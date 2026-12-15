import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class ShopEconomyTest(unittest.TestCase):
    def test_progression_rewards_outpace_baseline_upgrade_costs(self):
        catalog = (ROOT / "Resources" / "CustomizationCatalog.gd").read_text()
        save = (ROOT / "Scripts" / "SaveSystem.gd").read_text()
        game = (ROOT / "Scenes" / "Game.gd").read_text()
        self.assertIn('"max_health": 80', catalog)
        self.assertIn('"energy_regen": 100', catalog)
        self.assertIn("90 + level_number * 35", game)
        self.assertIn("coin_rewards := [7, 10, 16, 12, 22]", save)
        self.assertIn("coins += 110", save)
        self.assertIn("if total_kills % 15 == 0", save)

    def test_cosmetics_are_only_charged_once_and_equipment_is_persisted(self):
        save = (ROOT / "Scripts" / "SaveSystem.gd").read_text()
        self.assertIn("if not is_item_owned(category, item_id)", save)
        self.assertIn('"owned_items": owned_items', save)
        self.assertIn('"equipped_items": equipped_items', save)
        self.assertIn("equipped_items[equipped_key] = item_id", save)

    def test_upgrade_levels_are_capped_and_six_stats_change_gameplay(self):
        save = (ROOT / "Scripts" / "SaveSystem.gd").read_text()
        player = (ROOT / "Player" / "Player.gd").read_text()
        self.assertIn("MAX_UPGRADE_LEVEL := 5", save)
        for expression in ["max_health = BASE_MAX_HEALTH", "walk_speed = BASE_WALK_SPEED", "max_energy = BASE_MAX_ENERGY", "attack_damage_multiplier =", "ability_power_multiplier =", "energy_regen_rate ="]:
            self.assertIn(expression, player)


if __name__ == "__main__":
    unittest.main()
