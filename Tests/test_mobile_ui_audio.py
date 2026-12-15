import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class MobileUiAudioTest(unittest.TestCase):
    def test_menu_routes_to_every_requested_screen(self):
        menu = (ROOT / "Scenes" / "MainMenu.gd").read_text()
        for route in ["play", "levels", "shop", "settings", "about"]:
            self.assertIn('"%s"' % route, menu)
        self.assertIn("CUSTOMIZE", menu)
        self.assertIn("UPGRADE SHOP", menu)

    def test_pause_menu_has_all_actions_and_in_game_audio_controls(self):
        game = (ROOT / "Scenes" / "Game.gd").read_text()
        for action in ["RESUME", "RESTART RUN", "MAIN MENU", "SETTINGS"]:
            self.assertIn(action, game)
        self.assertIn("_set_music_volume", game)
        self.assertIn("_set_sfx_volume", game)
        self.assertIn("mobile_controls.visible = false", game)

    def test_audio_manager_is_registered_and_has_all_sound_categories(self):
        project = (ROOT / "project.godot").read_text()
        audio = (ROOT / "Scripts" / "AudioManager.gd").read_text()
        self.assertIn('AudioManager="*res://Scripts/AudioManager.gd"', project)
        for category in ["menu", "attack", "energy", "enemy", "boss", "victory", "defeat"]:
            self.assertIn('"%s"' % category, audio)
        self.assertIn("set_music_volume", audio)
        self.assertIn("set_sfx_volume", audio)

    def test_game_hud_has_wave_level_currencies_health_energy_and_touch_controls(self):
        game = (ROOT / "Scenes" / "Game.gd").read_text()
        for feature in ["LEVEL %02d", "health_bar", "energy_bar", "currency_label", "MobileControls", "boss_health_bar"]:
            self.assertIn(feature, game)
        enemy = (ROOT / "Enemies" / "Grunt.gd").read_text()
        self.assertIn("health_fill", enemy)


if __name__ == "__main__":
    unittest.main()
