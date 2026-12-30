import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


class DnyaOSDesktopConfigTests(unittest.TestCase):
    def test_all_requested_web_launchers_exist(self):
        launchers = {
            "whatsapp-web.desktop": "https://web.whatsapp.com/",
            "snapchat-web.desktop": "https://web.snapchat.com/",
            "youtube-web.desktop": "https://www.youtube.com/",
        }
        for filename, url in launchers.items():
            with self.subTest(filename=filename):
                content = (ROOT / "launchers" / filename).read_text()
                self.assertIn(url, content)
                self.assertRegex(content, r"(?m)^Exec=firefox-esr ")

    def test_dock_items_point_to_existing_desktop_launchers(self):
        dock_dir = ROOT / "theme" / "plank-launchers"
        for dock_item in sorted(dock_dir.glob("*.dockitem")):
            content = dock_item.read_text()
            match = re.search(r"(?m)^Launcher=file:///usr/share/applications/([^\n]+)$", content)
            self.assertIsNotNone(match, dock_item.name)
            self.assertTrue((ROOT / "launchers" / match.group(1)).is_file(), dock_item.name)
        self.assertGreaterEqual(len(list(dock_dir.glob("*.dockitem"))), 6)

    def test_build_installs_panel_compositor_and_dock_defaults(self):
        script = (ROOT / "build-dnyaos.sh").read_text()
        self.assertIn("theme/xfce4-panel.xml", script)
        self.assertIn("theme/xfwm4.xml", script)
        self.assertIn("theme/plank-launchers/*.dockitem", script)
        self.assertIn("app/dnyaos-dock-setup", script)
        self.assertTrue((ROOT / "theme" / "xfce4-panel.xml").is_file())
        self.assertTrue((ROOT / "theme" / "xfwm4.xml").is_file())

    def test_panel_and_dock_have_expected_layout(self):
        panel = (ROOT / "theme" / "xfce4-panel.xml").read_text()
        self.assertIn('value="applicationsmenu"', panel)
        self.assertIn('value="tasklist"', panel)
        self.assertIn('value="systray"', panel)
        self.assertIn('value="clock"', panel)
        dock_setup = (ROOT / "app" / "dnyaos-dock-setup").read_text()
        self.assertIn("icon-size", dock_setup)
        self.assertIn("zoom-enabled", dock_setup)

    def test_birthday_is_date_locked_and_has_manual_preview(self):
        app = (ROOT / "app" / "dnyaos-birthday").read_text()
        self.assertIn("(10,26)", app.replace(" ", ""))
        self.assertIn('parser.add_argument("--preview"', app)
        self.assertIn('parser.add_argument("--autostart"', app)


if __name__ == "__main__":
    unittest.main()
