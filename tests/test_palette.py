#!/usr/bin/env python3
"""Stub-based tests for noctwall/bin/noctwall-palette (no real generators).

Run: python3 -m unittest discover -s tests -v
"""
import json
import os
import stat
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parent.parent / "noctwall" / "bin" / "noctwall-palette"

ANSI = ["#1a1b26", "#f7768e", "#9ece6a", "#e0af68", "#7aa2f7", "#bb9af7",
        "#7dcfff", "#a9b1d6", "#414868", "#f7768e", "#9ece6a", "#e0af68",
        "#7aa2f7", "#bb9af7", "#7dcfff", "#c0caf5"]

STUBS = {
    "noctalia": """#!/usr/bin/env python3
import os, sys
with open(os.environ["CALLS"], "a") as fh: fh.write("noctalia " + " ".join(sys.argv[1:]) + "\\n")
if sys.argv[1:] == ["msg", "theme-mode-get"]: print(os.environ.get("STUB_MODE", "dark"))
if sys.argv[1:] == ["msg", "color-scheme-get"]: print(os.environ.get("STUB_SCHEME", "wallpaper vibrant"))
""",
    "matugen": """#!/usr/bin/env python3
import json, os, sys
with open(os.environ["CALLS"], "a") as fh: fh.write("matugen " + " ".join(sys.argv[1:]) + "\\n")
roles = {"primary": "#a8c7fa", "on_primary": "#062e6f", "secondary": "#c2c6dc",
         "on_secondary": "#2b3049", "tertiary": "#e2b6d9", "on_tertiary": "#44263d",
         "error": "#f2b8b5", "on_error": "#601410", "surface": "#111318",
         "on_surface": "#e2e2e9", "surface_variant": "#44474f",
         "on_surface_variant": "#c4c6d0", "outline": "#8e9099", "shadow": "#000000"}
print(json.dumps({"colors": {k: {"dark": {"color": v}, "light": {"color": v},
                                 "default": {"color": v}} for k, v in roles.items()}}))
""",
    "wal": """#!/usr/bin/env python3
import json, os, sys
with open(os.environ["CALLS"], "a") as fh: fh.write("wal " + " ".join(sys.argv[1:]) + "\\n")
ansi = %r
cache = os.path.join(os.environ["XDG_CACHE_HOME"], "wal")
os.makedirs(cache, exist_ok=True)
data = {"special": {"background": ansi[0], "foreground": ansi[15], "cursor": ansi[15]},
        "colors": {f"color{i}": c for i, c in enumerate(ansi)}}
with open(os.path.join(cache, "colors.json"), "w") as fh: json.dump(data, fh)
""" % ANSI,
    "wallust": """#!/usr/bin/env python3
import os, sys
with open(os.environ["CALLS"], "a") as fh: fh.write("wallust " + " ".join(sys.argv[1:]) + "\\n")
print("\\n".join(%r))
""" % ANSI,
}


class PaletteTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        self.home = root / "home"
        self.bin = root / "bin"
        self.bin.mkdir(parents=True)
        (self.home / ".config" / "noctwall").mkdir(parents=True)
        self.image = root / "wall.jpg"
        self.image.write_bytes(b"\xff\xd8\xff")
        self.calls = root / "calls.log"
        self.calls.touch()
        for name, body in STUBS.items():
            stub = self.bin / name
            stub.write_text(body)
            stub.chmod(stub.stat().st_mode | stat.S_IEXEC)

    def tearDown(self):
        self.tmp.cleanup()

    def run_tool(self, engine, mode="auto", stub_mode="dark", path=None, stub_scheme="wallpaper vibrant", matugen_scheme=None, extra=None):
        cfg = self.home / ".config" / "noctwall" / "config.json"
        section = {"engine": engine, "mode": mode}
        if matugen_scheme:
            section["matugenScheme"] = matugen_scheme
        if extra:
            section.update(extra)
        cfg.write_text(json.dumps({"palette": section}))
        env = dict(os.environ)
        env.update({
            "HOME": str(self.home),
            "XDG_CONFIG_HOME": str(self.home / ".config"),
            "XDG_CACHE_HOME": str(self.home / ".cache"),
            "CALLS": str(self.calls),
            "STUB_MODE": stub_mode,
            "STUB_SCHEME": stub_scheme,
            "PATH": path if path is not None else f"{self.bin}:{os.environ['PATH']}",
        })
        env.pop("NOCTWALL_CONFIG", None)
        res = subprocess.run([sys.executable, str(TOOL), str(self.image)],
                             capture_output=True, text=True, env=env)
        self.assertEqual(res.returncode, 0, res.stderr)
        return res

    def palette(self):
        path = self.home / ".config" / "noctalia" / "palettes" / "NoctWall.json"
        return json.loads(path.read_text()) if path.exists() else None

    def calls_text(self):
        return self.calls.read_text()

    def test_native_engine_is_noop(self):
        self.run_tool("noctalia")
        self.assertIsNone(self.palette())
        # only checks whether our custom palette needs handing back
        self.assertNotIn("color-scheme-set", self.calls_text())

    def test_missing_tool_falls_back(self):
        self.run_tool("matugen", path="/usr/bin:/bin")
        self.assertIsNone(self.palette())
        log = (self.home / ".cache" / "noctwall" / "palette.log").read_text()
        self.assertIn("not installed", log)

    def test_matugen(self):
        self.run_tool("matugen")
        pal = self.palette()
        self.assertEqual(pal["version"], 2)
        self.assertEqual(pal["dark"]["primary"], "#a8c7fa")
        self.assertEqual(pal["dark"]["surface"], "#111318")
        self.assertIn("terminal", pal["dark"])
        calls = self.calls_text()
        self.assertIn("--dry-run", calls)
        self.assertIn("noctalia msg color-scheme-set custom NoctWall", calls)
        self.assertNotIn("theme-mode-set", calls)  # auto must not pin the mode
        v4 = self.home / ".config" / "noctalia" / "colorschemes" / "NoctWall" / "NoctWall.json"
        self.assertTrue(v4.exists())

    def test_pywal_dark_and_light(self):
        self.run_tool("pywal")
        pal = self.palette()
        self.assertEqual(pal["dark"]["surface"], ANSI[0])
        self.assertEqual(pal["dark"]["terminal"]["normal"]["red"], ANSI[1])
        self.assertIn("wal -i", self.calls_text())
        self.assertIn("-n", self.calls_text())  # never sets the wallpaper
        self.calls.write_text("")
        self.run_tool("pywal", mode="light")
        self.assertIn("-l", self.calls_text())
        self.assertIn("noctalia msg theme-mode-set light", self.calls_text())

    def test_wallust(self):
        self.run_tool("wallust")
        pal = self.palette()
        self.assertEqual(pal["dark"]["surface"], ANSI[0])
        self.assertEqual(pal["dark"]["terminal"]["bright"]["white"], ANSI[15])
        calls = self.calls_text()
        self.assertIn("--print-scheme", calls)
        self.assertIn("dark16", calls)

    def test_auto_follows_noctalia_light(self):
        self.run_tool("wallust", stub_mode="light")
        self.assertIn("light16", self.calls_text())
        self.assertNotIn("theme-mode-set", self.calls_text())

    def test_schema_matches_noctalia_format2(self):
        self.run_tool("wallust")
        pal = self.palette()
        roles = {"primary", "on_primary", "secondary", "on_secondary",
                 "tertiary", "on_tertiary", "error", "on_error", "surface",
                 "on_surface", "surface_container", "on_surface_variant",
                 "outline_variant", "shadow", "hover", "on_hover", "terminal"}
        for variant in ("dark", "light"):
            self.assertEqual(set(pal[variant]), roles)
            term = pal[variant]["terminal"]
            self.assertEqual(set(term), {"normal", "bright", "foreground",
                                         "background", "selection_fg",
                                         "selection_bg", "cursor_text", "cursor"})

    def test_native_engine_restores_previous_scheme(self):
        self.run_tool("matugen")  # records 'wallpaper vibrant', selects custom
        self.calls.write_text("")
        self.run_tool("noctalia", stub_scheme="custom NoctWall")
        self.assertIn("noctalia msg color-scheme-set wallpaper vibrant",
                      self.calls_text())

    def test_matugen_scheme_type(self):
        self.run_tool("matugen", matugen_scheme="scheme-expressive")
        self.assertIn("--type scheme-expressive", self.calls_text())

    def test_noctalia_scheme_applied(self):
        self.run_tool("noctalia", extra={"noctaliaScheme": "m3-rainbow"})
        self.assertIn("noctalia msg color-scheme-set wallpaper m3-rainbow",
                      self.calls_text())

    def test_community_palette_applied(self):
        self.run_tool("noctalia", extra={"noctaliaScheme": "community:Lilac AMOLED"})
        self.assertIn("noctalia msg color-scheme-set community Lilac AMOLED",
                      self.calls_text())

    def test_pywal_backend(self):
        self.run_tool("pywal", extra={"pywalBackend": "colorz"})
        self.assertIn("--backend colorz", self.calls_text())

    def test_wallust_palette(self):
        self.run_tool("wallust", extra={"wallustPalette": "softdark16"})
        self.assertIn("-p softdark16", self.calls_text())

    def test_double_invocation_deduped(self):
        # WallpaperFx and backend-set.sh both fire for one wallpaper change
        self.run_tool("matugen")
        self.run_tool("matugen")
        self.assertEqual(self.calls_text().count("matugen image"), 1)

    def test_generator_failure_keeps_native(self):
        stub = self.bin / "matugen"
        stub.write_text("#!/bin/sh\nexit 3\n")
        stub.chmod(stub.stat().st_mode | stat.S_IEXEC)
        self.run_tool("matugen")
        self.assertIsNone(self.palette())
        log = (self.home / ".cache" / "noctwall" / "palette.log").read_text()
        self.assertIn("failed", log)


if __name__ == "__main__":
    unittest.main()
