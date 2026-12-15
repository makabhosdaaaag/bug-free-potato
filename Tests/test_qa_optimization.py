import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class QualityAssuranceContracts(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text()

    def test_player_has_buffered_jumps_dash_hits_and_death_lockout(self):
        player = self.read("Player/Player.gd")
        for token in ["JUMP_BUFFER", "COYOTE_TIME", "_apply_dash_hits", "dash_hit_ids", "set_physics_process(false)"]:
            self.assertIn(token, player)

    def test_multitouch_tracks_finger_ids_and_releases_on_background(self):
        touch = self.read("UI/MobileControls.gd")
        self.assertIn("finger_actions[touch.index]", touch)
        self.assertIn("touch_counts[action]", touch)
        self.assertIn("NOTIFICATION_APPLICATION_PAUSED", touch)
        self.assertIn("_release_all_fingers()", touch)

    def test_save_writes_are_debounced_and_lifecycle_flushes(self):
        save = self.read("Scripts/SaveSystem.gd")
        self.assertIn("save_timer.wait_time = 0.75", save)
        self.assertIn("func _queue_save()", save)
        self.assertIn("NOTIFICATION_APPLICATION_PAUSED", save)
        self.assertIn("NOTIFICATION_WM_CLOSE_REQUEST", save)

    def test_rendering_is_static_for_backdrop_and_mobile_icons_are_throttled(self):
        backdrop = self.read("Maps/ArenaBackdrop.gd")
        controls = self.read("UI/MobileControls.gd")
        self.assertNotIn("func _process", backdrop)
        self.assertIn("cooldown_redraw_timer = 0.1", controls)
        self.assertIn('window/stretch/aspect="keep"', self.read("project.godot"))

    def test_no_network_client_or_remote_dependency_is_used(self):
        scripts = [p for p in ROOT.rglob("*.gd") if ".git" not in p.parts]
        text = "\n".join(p.read_text() for p in scripts)
        for remote_api in ["HTTPRequest.new()", "WebSocketPeer.new()", "PacketPeerUDP.new()"]:
            self.assertNotIn(remote_api, text)


if __name__ == "__main__":
    unittest.main()
