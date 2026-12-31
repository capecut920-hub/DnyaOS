import configparser
import pathlib
import re
import unittest
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parents[1]


class DnyaOSDesktopConfigTests(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_all_desktop_launchers_have_required_entry_fields(self):
        for launcher_path in sorted((ROOT / "launchers").glob("*.desktop")):
            with self.subTest(launcher=launcher_path.name):
                parser = configparser.ConfigParser(interpolation=None, strict=False)
                parser.read(launcher_path, encoding="utf-8")
                self.assertIn("Desktop Entry", parser)
                entry = parser["Desktop Entry"]
                self.assertEqual(entry.get("Type"), "Application")
                self.assertTrue(entry.get("Name", "").strip())
                self.assertTrue(entry.get("Exec", "").strip())

    def test_requested_web_launchers_are_valid_and_present(self):
        launchers = {
            "whatsapp-web.desktop": "https://web.whatsapp.com/",
            "snapchat-web.desktop": "https://web.snapchat.com/",
            "youtube-web.desktop": "https://www.youtube.com/",
        }
        for filename, url in launchers.items():
            with self.subTest(filename=filename):
                content = self.read(f"launchers/{filename}")
                self.assertIn("[Desktop Entry]", content)
                self.assertIn(f"Exec=firefox-esr --new-window {url}", content)
                self.assertIn("Type=Application", content)

    def test_every_dock_item_resolves_to_a_real_launcher(self):
        dock_dir = ROOT / "theme" / "plank-launchers"
        dock_items = sorted(dock_dir.glob("*.dockitem"))
        self.assertGreaterEqual(len(dock_items), 7)
        for dock_item in dock_items:
            with self.subTest(dock_item=dock_item.name):
                content = dock_item.read_text(encoding="utf-8")
                self.assertIn("[PlankItemsDockItemPreferences]", content)
                match = re.search(
                    r"(?m)^Launcher=file:///usr/share/applications/([^\n]+)$",
                    content,
                )
                self.assertIsNotNone(match)
                target = match.group(1)
                if target == "vlc.desktop":
                    self.assertRegex(
                        self.read("package-lists/dnyaos.list.chroot"),
                        r"(?m)^vlc$",
                    )
                else:
                    self.assertTrue((ROOT / "launchers" / target).is_file())

    def test_all_required_runtime_packages_are_included(self):
        packages = set(self.read("package-lists/dnyaos.list.chroot").split())
        for package in (
            "firefox-esr", "thunar", "xfce4-terminal", "plank",
            "picom", "conky-all", "playerctl", "vlc",
            "network-manager", "network-manager-gnome",
            "pipewire", "wireplumber", "python3-tk",
            "xfce4-panel", "xfce4-whiskermenu-plugin",
        ):
            with self.subTest(package=package):
                self.assertIn(package, packages)

    def test_build_copies_dock_items_and_desktop_launchers(self):
        script = self.read("build-dnyaos.sh")
        self.assertIn("theme/plank-launchers/*.dockitem", script)
        self.assertIn("cp launchers/*.desktop", script)
        self.assertIn("config/includes.chroot/etc/skel/.config/plank/dock1/launchers", script)

    def test_custom_xfce_panel_is_valid_and_all_plugins_are_installed(self):
        panel_path = ROOT / "theme" / "xfce4-panel.xml"
        root = ET.parse(panel_path).getroot()
        panel = root.find("./property[@name='panels']/property[@name='panel-1']")
        self.assertIsNotNone(panel)
        ids = [
            node.attrib["value"]
            for node in panel.findall("./property[@name='plugin-ids']/value")
        ]
        plugins = root.findall("./property[@name='plugins']/property")
        plugin_ids = [node.attrib["name"].removeprefix("plugin-") for node in plugins]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertEqual(set(ids), set(plugin_ids))
        plugin_types = {node.attrib.get("value") for node in plugins}
        self.assertTrue({"whiskermenu", "tasklist", "separator", "systray", "clock", "actions"}.issubset(plugin_types))
        script = self.read("build-dnyaos.sh")
        self.assertIn("cp theme/xfce4-panel.xml", script)

    def test_picom_and_xfwm_do_not_both_composite(self):
        script = self.read("build-dnyaos.sh")
        xfwm = self.read("theme/xfwm4.xml")
        self.assertIn("picom --config /etc/xdg/picom.conf", self.read("app/dnyaos-effects-autostart.desktop"))
        self.assertIn("xfwm4.xml", script)
        self.assertIn('name="use_compositing" type="bool" value="false"', xfwm)
        self.assertIn('backend = "xrender";', self.read("theme/picom.conf"))
        self.assertIn("vsync = false;", self.read("theme/picom.conf"))

    def test_conky_uses_desktop_layer_and_lower_refresh_rate(self):
        conky = self.read("theme/dnyaos-widgets.conf")
        self.assertIn("own_window_type = 'desktop'", conky)
        self.assertIn("update_interval = 2.0", conky)
        self.assertNotIn("own_window_type = 'normal'", conky)

    def test_security_repository_is_not_duplicated(self):
        script = self.read("build-dnyaos.sh")
        self.assertIn("--security true", script)
        self.assertNotIn("dnyaos-security.list.chroot", script)
        self.assertFalse((ROOT / "config-templates" / "dnyaos-security.list.chroot").exists())

    def test_birthday_autostart_and_preview_are_separated(self):
        app = self.read("app/dnyaos-birthday")
        script = self.read("build-dnyaos.sh")
        preview = self.read("app/dnyaos-birthday-preview.desktop")
        self.assertIn("(10,26)", app.replace(" ", ""))
        self.assertIn('parser.add_argument("--preview"', app)
        self.assertIn('parser.add_argument("--autostart"', app)
        self.assertIn("dnyaos-birthday --autostart", self.read("app/dnyaos-birthday-autostart.desktop"))
        self.assertIn("cp app/dnyaos-birthday.desktop config/includes.chroot/etc/skel/Desktop/", script)
        self.assertNotIn("dnyaos-birthday-preview.desktop config/includes.chroot/etc/skel/Desktop/", script)
        self.assertIn("NoDisplay=true", preview)
        self.assertIn("dnyaos-birthday --preview in Terminal", app)

    def test_birthday_python_source_compiles(self):
        compile(self.read("app/dnyaos-birthday"), "app/dnyaos-birthday", "exec")

    def test_interactive_media_remote_is_installed_and_has_controls(self):
        app = self.read("app/dnyaos-media-center")
        launcher = self.read("launchers/dnyaos-media-center.desktop")
        script = self.read("build-dnyaos.sh")
        packages = set(self.read("package-lists/dnyaos.list.chroot").split())
        compile(app, "app/dnyaos-media-center", "exec")
        self.assertIn('"previous"', app)
        self.assertIn('"play-pause"', app)
        self.assertIn('"next"', app)
        self.assertIn("playerctl", app)
        self.assertIn("Exec=/usr/local/bin/dnyaos-media-center", launcher)
        self.assertIn("cp app/dnyaos-media-center", script)
        self.assertIn("chmod 0755 config/includes.chroot/usr/local/bin/dnyaos-media-center", script)
        self.assertIn("python3-gi", packages)
        self.assertIn("gir1.2-gtk-3.0", packages)

    def test_media_control_dock_item_has_matching_launcher(self):
        dock = self.read("theme/plank-launchers/media-controls.dockitem")
        self.assertIn("Launcher=file:///usr/share/applications/dnyaos-media-center.desktop", dock)
        self.assertTrue((ROOT / "launchers" / "dnyaos-media-center.desktop").is_file())


    def test_every_app_and_launcher_desktop_entry_is_well_formed(self):
        desktop_files = sorted((ROOT / "app").glob("*.desktop")) + sorted((ROOT / "launchers").glob("*.desktop"))
        self.assertGreaterEqual(len(desktop_files), 10)
        for path in desktop_files:
            with self.subTest(desktop_file=path.relative_to(ROOT).as_posix()):
                parser = configparser.ConfigParser(interpolation=None, strict=False)
                parser.read(path, encoding="utf-8")
                self.assertIn("Desktop Entry", parser)
                entry = parser["Desktop Entry"]
                self.assertEqual(entry.get("Type"), "Application")
                self.assertTrue(entry.get("Name", "").strip())
                self.assertTrue(entry.get("Exec", "").strip())

    def test_all_theme_xml_and_svg_files_are_well_formed(self):
        for path in sorted((ROOT / "theme").glob("*.xml")) + sorted((ROOT / "theme").glob("*.svg")):
            with self.subTest(asset=path.name):
                ET.parse(path)

    def test_package_list_has_no_duplicate_package_entries(self):
        packages = [
            line.strip()
            for line in self.read("package-lists/dnyaos.list.chroot").splitlines()
            if line.strip() and not line.lstrip().startswith("#")
        ]
        self.assertEqual(len(packages), len(set(packages)))

    def test_build_script_restores_temporary_live_build_patch(self):
        script = self.read("build-dnyaos.sh")
        self.assertIn("restore_live_build_helper", script)
        self.assertIn("trap restore_live_build_helper EXIT", script)
        self.assertNotIn("lb clean --purge || true", script)

    def test_build_removes_stale_iso_before_starting(self):
        script = self.read("build-dnyaos.sh")
        self.assertIn("rm -f out/DnyaOS-live-amd64.iso out/DnyaOS-live-amd64.iso.sha256", script)


if __name__ == "__main__":
    unittest.main()
