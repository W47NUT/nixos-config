#!/usr/bin/env python3
"""Unit fixtures test formatting, never stand in for live compositor validation."""
import importlib.util
from pathlib import Path
import unittest

path = Path(__file__).resolve().parents[1] / "profiles/caelestia/shortcuts.py"
spec = importlib.util.spec_from_file_location("shortcuts", path)
assert spec is not None and spec.loader is not None
viewer = importlib.util.module_from_spec(spec)


class ReferenceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        assert path.is_file(), "shortcut viewer is missing"
        assert spec is not None and spec.loader is not None
        spec.loader.exec_module(viewer)

    def test_live_bindings_only_and_no_duplicate_rows(self):
        binding = dict(modmask=64, key="slash", description="Reference · Keyboard shortcuts", dispatcher="__lua", arg="1")
        rows = viewer.format_bindings([binding, binding, dict(binding, key="F13", description="", dispatcher="exec", arg="example")])
        self.assertEqual(len(rows), 2)
        self.assertIn("Super + /", rows[1] if "Reference" in rows[1] else rows[0])
        self.assertTrue(any("example" in row for row in rows))
        self.assertFalse(any("Obsidian" in row for row in rows))

    def test_modifiers_mouse_and_submaps(self):
        rows = viewer.format_bindings([dict(modmask=65, key="mouse:272", description="Windows · Drag", submap="resize", release=True)])
        self.assertIn("Super + Shift + Left mouse", rows[0])
        self.assertIn("resize", rows[0])
        self.assertIn("release", rows[0])

    def test_toggle_during_shutdown_is_successful_dismissal(self):
        import fcntl
        import hashlib
        import os
        import tempfile
        import threading
        identity = hashlib.sha256(os.environ.get("HYPRLAND_INSTANCE_SIGNATURE", "unknown").encode()).hexdigest()[:12]
        with tempfile.TemporaryDirectory(prefix="s-") as tmp:
            runtime = Path(tmp)
            holder = open(runtime / f"caelestia-shortcuts-{identity}.lock", "w")
            fcntl.flock(holder, fcntl.LOCK_EX)
            timer = threading.Timer(0.05, holder.close)
            timer.start()
            try:
                self.assertEqual(viewer.show([], runtime / "missing-theme", runtime), 0)
            finally:
                timer.join()
                holder.close()

    def test_missing_bind_data_is_not_silently_accepted(self):
        with self.assertRaises(ValueError):
            viewer.format_bindings({"error": "no compositor"})


if __name__ == "__main__":
    unittest.main()
