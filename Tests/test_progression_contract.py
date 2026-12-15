from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ProgressionContractTest(unittest.TestCase):
    def test_catalog_has_ten_multiwave_levels_and_three_boss_ids(self):
        catalog = (ROOT / "Resources" / "LevelCatalog.gd").read_text()
        self.assertEqual(len(re.findall(r'"name":', catalog)), 10)
        self.assertEqual(len(re.findall(r'"enemy_count":', catalog)), 10)
        self.assertEqual(
            len(re.findall(r'"boss": "(?:neon_warden|rift_behemoth|eclipse_sovereign)"', catalog)),
            4,
        )

    def test_each_boss_has_phase_ai_and_is_registered(self):
        game = (ROOT / "Scenes" / "Game.gd").read_text()
        for filename, boss_id in [
            ("NeonWarden.gd", "neon_warden"),
            ("RiftBehemoth.gd", "rift_behemoth"),
            ("EclipseSovereign.gd", "eclipse_sovereign"),
        ]:
            with self.subTest(boss=filename):
                source = (ROOT / "Bosses" / filename).read_text()
                self.assertIn('boss_id = &"%s"' % boss_id, source)
                self.assertIn("func _boss_step", source)
                self.assertIn('"%s": preload' % boss_id, game)
                self.assertTrue((ROOT / "Bosses" / filename.replace(".gd", ".tscn")).is_file())

    def test_shop_currency_upgrades_and_customization_are_saved(self):
        save = (ROOT / "Scripts" / "SaveSystem.gd").read_text()
        player = (ROOT / "Player" / "Player.gd").read_text()
        catalog = (ROOT / "Resources" / "CustomizationCatalog.gd").read_text()
        shop = (ROOT / "Scenes" / "Shop.gd").read_text()
        for upgrade in ["max_health", "movement_speed", "energy_capacity", "attack_damage", "ability_power", "energy_regen"]:
            self.assertIn('"%s"' % upgrade, save)
            self.assertIn('"%s"' % upgrade, catalog)
        self.assertIn("purchase_upgrade", shop)
        self.assertIn("purchase_or_equip_item", shop)
        self.assertIn("owned_items", save)
        self.assertIn("apply_customization", player)
        self.assertIn("award_enemy_reward", save)
        self.assertIn("award_boss_reward", save)

    def test_locked_level_guard_rewards_and_local_save_are_present(self):
        save = (ROOT / "Scripts" / "SaveSystem.gd").read_text()
        game = (ROOT / "Scenes" / "Game.gd").read_text()
        level_select = (ROOT / "Scenes" / "LevelSelect.gd").read_text()
        self.assertIn("func is_level_unlocked", save)
        self.assertIn("func complete_level", save)
        self.assertIn("SaveSystem.is_level_unlocked(level_number)", game)
        self.assertIn("SaveSystem.complete_level(level_number", game)
        self.assertIn("button.disabled = not unlocked", level_select)


if __name__ == "__main__":
    unittest.main()
