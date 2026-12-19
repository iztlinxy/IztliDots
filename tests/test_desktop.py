"""Regression tests for the desktop. No live YASB instance or devices required."""

import json
import os
import re
import subprocess
import tempfile
import unittest
from pathlib import Path

import PySide6
import yaml
from PySide6.QtCore import QObject, Property, QUrl, Signal
from PySide6.QtGui import QGuiApplication, QRawFont
from PySide6.QtQml import QJSEngine, QQmlComponent, QQmlEngine

ROOT = Path(__file__).resolve().parents[1]
YASB = ROOT / "yasb"
FRAME = yaml.safe_load((YASB / "config.yaml").read_text(encoding="utf-8"))
GLAZE = yaml.safe_load((ROOT / "glazewm/config.yaml").read_text(encoding="utf-8"))
APP = QGuiApplication.instance() or QGuiApplication([])


def settings_engine(folder):
    # Load the real singletons against an in-memory store, never the user profile.
    module = Path(folder) / "Yasb"
    module.mkdir()
    (module / "qmldir").write_text("module Yasb\nsingleton FileStore 1.0 FileStore.qml\n")
    (module / "FileStore.qml").write_text("""pragma Singleton
import QtQml
QtObject {
    property string data: "invalid"
    property bool managed: true
    function exists(path) { return managed }
    function read(path) { return data }
    function write(path, text) { data = text; return true }
}
""")
    engine = QQmlEngine()
    engine.addImportPath(folder)
    return engine


class DesktopTests(unittest.TestCase):
    def test_typography(self):
        # Resolve the real QML font files, not similarly named system fonts.
        with tempfile.TemporaryDirectory() as folder:
            engine = settings_engine(folder)
            probe = QQmlComponent(engine)
            probe.setData(b"""
import QtQuick
import "settings"
import "modules/launcher/Actions.js" as Actions
Item {
    property bool loaded: [Typography.google, Typography.rubik, Typography.caskaydia, Typography.material]
        .every(loader => loader.status === FontLoader.Ready)
    property bool actionsReady: Actions.matching("").every(action => Symbols[action.symbol]?.length === 1)
    UiText { objectName: "body"; text: "YACS" }
    UiText { objectName: "clock"; text: "12:34"; font.family: Typography.clock }
    UiText { objectName: "mono"; text: "100%"; font.family: Typography.mono }
    MaterialIcon { objectName: "icon"; text: Symbols.wifi; font.pixelSize: 24 }
}
""", QUrl.fromLocalFile(str(YASB / "TypographyProbe.qml")))
            self.assertTrue(probe.isReady(), probe.errorString())
            obj = probe.create()
            self.assertIsNotNone(obj, probe.errorString())
            self.assertTrue(obj.property("loaded"))
            self.assertTrue(obj.property("actionsReady"))
            fonts = {item.objectName(): QRawFont.fromFont(item.property("font"))
                     for item in obj.children() if item.objectName()}
            self.assertEqual(fonts["body"].familyName(), "Google Sans Flex")
            self.assertEqual(fonts["clock"].familyName(), "Rubik")
            self.assertIn(fonts["mono"].familyName(), ("CaskaydiaCove Nerd Font", "CaskaydiaCove NF"))
            self.assertEqual(fonts["icon"].familyName(), "Material Symbols Rounded")
            catalog = (YASB / "settings/Symbols.qml").read_text(encoding="utf-8")
            glyphs = re.findall(r'property string (\w+): "\\u([0-9a-f]{4})"', catalog)
            self.assertTrue(glyphs)
            for name, code in glyphs:
                self.assertTrue(fonts["icon"].supportsCharacter(int(code, 16)), name)

    def test_frame(self):
        self.assertTrue((YASB / "themes" / (FRAME["theme"] + ".qml")).is_file())
        bars = FRAME["bars"].values()
        self.assertCountEqual([b["edge"] for b in bars], ["left", "top", "right", "bottom"])
        for bar in bars:
            self.assertTrue((YASB / "layouts" / (bar["layout"] + ".qml")).is_file())
            for slot in bar["widgets"].values():
                for name in slot:
                    entry = YASB / "widgets" / name / (name + ".qml")
                    self.assertTrue(entry.is_file(), entry)

    def test_hotkeys(self):
        settings = (YASB / "settings/Desktop.qml").read_text(encoding="utf-8")
        yasb_keys = dict(re.findall(r'property string (\w+Key): "([^"]+)"', settings))
        self.assertTrue(yasb_keys)
        self.assertEqual(len(yasb_keys), len(set(yasb_keys.values())), "Duplicate YASB shortcut")

        glazewm_keys = [key for row in GLAZE["keybindings"] for key in row["bindings"]]
        self.assertEqual(len(glazewm_keys), len(set(glazewm_keys)), "Duplicate GlazeWM shortcut")

        self.assertFalse(set(yasb_keys.values()).intersection(glazewm_keys), "Duplicate global shortcut")

        catalog = (YASB / "modules/shortcuts/ShortcutCatalog.js").read_text(encoding="utf-8")
        entries = json.loads(catalog.split("var entries = ", 1)[1].strip().removesuffix(";"))
        self.assertEqual(set(yasb_keys.values()), {
            key for entry in entries if entry["source"] == "YASB" and entry["mode"] == "global"
            for key in entry["keys"]
        }, "YASB shortcut reference is out of date")
        expected = [
            (row["bindings"], row["commands"], "resize")
            for mode in GLAZE["binding_modes"] if mode["name"] == "resize"
            for row in mode["keybindings"]
        ] + [(row["bindings"], row["commands"], "global") for row in GLAZE["keybindings"]]
        actual = [(entry["keys"], entry["commands"], entry["mode"])
                  for entry in entries if entry["source"] == "GlazeWM"]
        self.assertEqual(expected, actual, "GlazeWM shortcut reference is out of date")
        self.assertTrue(all(entry["description"] for entry in entries))

    def test_palette(self):
        palette = YASB / "settings/Caelestia.qml"
        colors = palette.read_text(encoding="utf-8")
        effects = GLAZE["window_effects"]
        for window, role in [("focused_window", "rose"), ("other_windows", "divider")]:
            color = effects[window]["border"]["color"]
            self.assertIn(f'color {role}: "{color}"', colors)
        for path in YASB.rglob("*.qml"):
            if path != palette:
                self.assertNotRegex(path.read_text(encoding="utf-8"), r'"#[0-9a-fA-F]{3,8}"', str(path))

    def test_launcher(self):
        engine = QJSEngine()
        script = (YASB / "modules/launcher/Actions.js").read_text(encoding="utf-8")
        result = engine.evaluate(script + "\nmatching")
        self.assertTrue(result.isCallable(), result.toString())
        for term, first in [
            ("musica", "media"), (" FONDOS ", "wallpapers"), ("weather", "weather"),
            ("CALCULADORA", "calculator"), ("ventanas", "windows"),
            ("Music", "media"), ("Random wallpaper", "random"), ("Unit converter", "units"),
        ]:
            self.assertEqual(result.call([term]).toVariant()[0]["id"], first)
        self.assertEqual(result.call(["shutdown"]).toVariant(), [])
        actions = result.call([""]).toVariant()
        self.assertEqual({a["page"] for a in actions if "page" in a}, set(range(4)))
        self.assertEqual(len(actions), len({a["id"] for a in actions}))

    def test_yacs_release_order(self):
        engine = QJSEngine()
        script = (YASB / "services/YacsRelease.js").read_text(encoding="utf-8")
        result = engine.evaluate(script + """
const recent = [
    { tag_name: "v0.9.0" },
    { tag_name: "v1.0.0-beta.10", prerelease: true },
    { tag_name: "v1.0.0-beta.2", prerelease: true },
    { tag_name: "v3.0.0", draft: true },
    { tag_name: "v2.0.0-rc.1", prerelease: true },
    { tag_name: "v2.00.0" },
    { tag_name: "v0.10.0" }
]
const stable = newestRelease(recent, false)
const beta = newestRelease(recent, true)
const releaseOrder = {
    stable: stable.tag,
    beta: beta.tag,
    promotion: compareVersions(parseVersion("1.0.0"), beta.version),
    invalid: parseVersion("1.0.0" + String.fromCharCode(10)) === null
}
releaseOrder
""")
        self.assertFalse(result.isError(), result.toString())
        self.assertEqual(result.toVariant(), {
            "stable": "v0.10.0",
            "beta": "v1.0.0-beta.10",
            "promotion": 1,
            "invalid": True,
        })

    def test_yacs_updates_native_response(self):
        payload = {"releases": [{
            "tag_name": "v0.2.0",
            "assets": [
                {"name": "YACS-Setup-v0.2.0-x64.exe", "state": "uploaded"},
                {"name": "YACS-v0.2.0.zip", "state": "uploaded"},
            ],
        }]}

        class Response(QObject):
            changed = Signal()
            data = Property("QVariant", lambda self: payload, notify=changed)
            output = Property(str, lambda self: json.dumps(payload), notify=changed)

        response = Response()
        with tempfile.TemporaryDirectory() as folder:
            engine = settings_engine(folder)
            engine.rootContext().setContextProperty("releaseResponse", response)
            module = Path(folder) / "Yasb"
            with (module / "qmldir").open("a") as file:
                file.write("Process 1.0 Process.qml\n")
            (module / "Process.qml").write_text("""import QtQml
QtObject {
    property var command
    property string format
    property int timeout
    property bool running: false
    property var data: releaseResponse.data
    property string output: releaseResponse.output
    signal finished(int code)
    signal failed(string message)
    function run() { finished(0) }
}
""")
            services = Path(folder) / "services"
            services.mkdir()
            (services / "qmldir").write_text("singleton YacsUpdates 1.0 YacsUpdates.qml\n")
            for name in ("YacsUpdates.qml", "YacsRelease.js"):
                (services / name).write_bytes((YASB / "services" / name).read_bytes())
            probe = QQmlComponent(engine)
            probe.setData(b"""
import QtQml
import Yasb
import "services" as Services
QtObject {
    property var monitor: Services.YacsUpdates
    function check(managed) {
        FileStore.managed = managed
        FileStore.data = '{"name":"YACS","version":"0.1.0"}'
        monitor.check()
    }
}
""", QUrl.fromLocalFile(str(Path(folder) / "UpdatesProbe.qml")))
            self.assertTrue(probe.isReady(), probe.errorString())
            obj = probe.create()
            self.assertIsNotNone(obj, probe.errorString())
            monitor = obj.property("monitor")
            for managed, filename in [
                (True, "YACS-Setup-v0.2.0-x64.exe"),
                (False, "YACS-v0.2.0.zip"),
            ]:
                with self.subTest(managed=managed):
                    obj.check(managed)
                    self.assertEqual(monitor.property("error"), "")
                    self.assertEqual(monitor.property("latestVersion"), "0.2.0")
                    self.assertTrue(monitor.property("downloadUrl").endswith("/" + filename))
                    self.assertTrue(monitor.property("checked").isValid())

            for payload, error in [
                ({"releases": []}, ""),
                ({"error": "GitHub rate limit reached."}, "GitHub rate limit reached."),
                ({"releases": {}}, "The Windows release check returned an unreadable response."),
            ]:
                with self.subTest(payload=payload):
                    response.changed.emit()
                    obj.check(True)
                    self.assertEqual(monitor.property("error"), error)
                    self.assertEqual(monitor.property("downloadUrl"), "")

    def test_preferences(self):
        with tempfile.TemporaryDirectory() as folder:
            engine = settings_engine(folder)
            probe = QQmlComponent(engine)
            probe.setData(b"""
import QtQml
import Yasb
import "settings"
QtObject {
    property bool recovered: Desktop.warning.length > 0
    property bool volume: Desktop.enabled("volume")
    property bool saves: FileStore.data.includes('"volume": false')
    function toggle() { Desktop.toggle("volume") }
    function restore() { Desktop.save({}) }
}
""", QUrl.fromLocalFile(str(YASB / "Probe.qml")))
            self.assertTrue(probe.isReady(), probe.errorString())
            obj = probe.create()
            self.assertTrue(obj.property("recovered"))
            self.assertTrue(obj.property("volume"))
            obj.toggle()
            self.assertFalse(obj.property("volume"))
            self.assertTrue(obj.property("saves"))
            obj.restore()
            self.assertTrue(obj.property("volume"))
            self.assertFalse(obj.property("recovered"))

    def test_qml(self):
        core = Path(os.environ.get("YASB_INSTALL_DIR", r"C:\Program Files\YASB")) / "core"
        self.assertTrue((core / "qmltypes/Yasb/plugins.qmltypes").exists(),
                        "Install YASB 3 or set YASB_INSTALL_DIR")
        lint = Path(PySide6.__file__).parent / "qmllint.exe"
        subprocess.run([lint, "--ignore-settings", "--max-warnings", "0",
                        "-I", core / "qml", "-I", core / "qmltypes",
                        *sorted(YASB.rglob("*.qml"))], check=True)


if __name__ == "__main__":
    unittest.main()
