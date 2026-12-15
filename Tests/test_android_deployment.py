import configparser
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class AndroidDeploymentTest(unittest.TestCase):
    def test_android_export_presets_cover_debug_release_and_bundle(self):
        config = configparser.ConfigParser(interpolation=None)
        config.read(ROOT / "export_presets.example.cfg")
        self.assertEqual(config["preset.0"]["platform"].strip('"'), "Android")
        self.assertEqual(config["preset.0"]["export_path"].strip('"'), "build/android/NeonRonin-debug.apk")
        self.assertEqual(config["preset.1"]["export_path"].strip('"'), "build/android/NeonRonin-release.apk")
        self.assertEqual(config["preset.2"]["export_path"].strip('"'), "build/android/NeonRonin-release.aab")
        self.assertEqual(config["preset.2.options"]["gradle_build/export_format"], "1")

    def test_metadata_and_offline_mobile_defaults(self):
        project = (ROOT / "project.godot").read_text()
        presets = (ROOT / "export_presets.example.cfg").read_text()
        self.assertIn('config/name="Neon Ronin"', project)
        self.assertIn('config/version="1.0.0"', project)
        self.assertIn('config/icon="res://Assets/neon_ronin_icon.png"', project)
        self.assertIn("window/handheld/orientation=0", project)
        self.assertIn('package/unique_name="com.neonronin.game"', presets)
        self.assertIn("gradle_build/min_sdk=23", presets)
        self.assertIn("gradle_build/target_sdk=36", presets)
        self.assertIn("permissions/internet=false", presets)
        self.assertIn("permissions/custom_permissions=PackedStringArray()", presets)

    def test_local_secrets_and_artifact_outputs_are_ignored(self):
        ignore = (ROOT / ".gitignore").read_text()
        self.assertIn("/export_presets.cfg", ignore)
        self.assertIn("*.keystore", ignore)
        self.assertIn("/build/", ignore)
        self.assertTrue((ROOT / "ANDROID_DEPLOYMENT.md").is_file())
        self.assertTrue((ROOT / "scripts" / "build_android.sh").is_file())

    def test_icon_assets_exist(self):
        icon = ROOT / "Assets" / "neon_ronin_icon.png"
        icon_192 = ROOT / "Assets" / "neon_ronin_icon_192.png"
        self.assertTrue(icon.is_file())
        self.assertTrue(icon_192.is_file())
        self.assertGreater(icon.stat().st_size, 4096)
        self.assertGreater(icon_192.stat().st_size, 2048)


if __name__ == "__main__":
    unittest.main()
