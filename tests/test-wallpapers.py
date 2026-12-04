#!/usr/bin/env python3
"""Drive Monitor Wallpapers against an isolated home and simulated monitor IPC."""

import json
import os
from pathlib import Path
import runpy
import sys
import tempfile
import unittest
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "hosts/x86_64-linux/aorus/wallpapers.py"
PRIMARY, LG, ACER = OUTPUTS = ("DP-2", "HDMI-A-1", "DP-1")


class RotationTests(unittest.TestCase):
    def setUp(self):
        self.home = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.state = self.home / "custom state/caelestia/wallpaper"
        self.collection = self.home / ".local/share/wallpapers/community"
        self.collection.mkdir(parents=True)
        self.images = {}

    def image(self, name, *, contents=None):
        path = self.collection / name
        path.write_bytes(name.encode() if contents is None else contents)
        self.images[name] = path
        return path

    def state_file(self, output):
        return self.state / ("path.txt" if output == PRIMARY else f"outputs/{output}.txt")

    def write(self, output, image):
        path = self.state_file(output)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(str(image))

    def assignments(self, outputs=OUTPUTS):
        return [Path(self.state_file(output).read_text()) for output in outputs]

    def rotate(self, outputs=OUTPUTS, *, after_lock=None, default_state=False):
        state_home = "" if default_state else str(self.state.parent.parent)

        def caelestia(command, *, check, env=None):
            self.assertEqual(command[:3], ["caelestia", "wallpaper", "-f"])
            self.assertTrue(check)
            self.assertIn(Path(command[3]), self.images.values())
            self.assertEqual((env or os.environ)["XDG_STATE_HOME"], str(self.state.parent.parent))
            self.write(PRIMARY, command[3])

        def monitors(names):
            return json.dumps([{"name": name} for name in names]).encode()

        with (
            patch.dict(os.environ, HOME=str(self.home), XDG_STATE_HOME=state_home,
                       HYPRLAND_INSTANCE_SIGNATURE="isolated"),
            patch.object(sys, "argv", [str(SCRIPT), "--rotate"]),
            patch("subprocess.check_output", side_effect=[
                monitors(outputs), monitors(outputs if after_lock is None else after_lock)
            ]) as hyprctl,
            patch("subprocess.run", side_effect=caelestia) as cli,
            patch("random.shuffle", side_effect=list.sort),
        ):
            runpy.run_path(str(SCRIPT), run_name="__main__")
        hyprctl.assert_called_with(["hyprctl", "-j", "monitors"])
        return cli

    def test_three_monitors_rotate_to_distinct_images(self):
        before = [self.image(name) for name in ("A.png", "B.png", "C.png")]
        for output, image in zip(OUTPUTS, before, strict=True):
            self.write(output, image)

        cli = self.rotate()
        after = self.assignments()
        self.assertCountEqual(after, before, [image.stem for image in after])
        self.assertTrue(all(old != new for old, new in zip(before, after, strict=True)))
        self.assertEqual(cli.call_count, 1)
        self.assertEqual(cli.call_args.args[0], ["caelestia", "wallpaper", "-f", str(after[0])])
        self.assertFalse((self.home / ".local/state").exists())

    def test_rotation_changes_images_even_when_the_collection_contains_copies(self):
        before = [b"A", b"B", b"C"]
        for output, contents in zip(OUTPUTS, before, strict=True):
            initial = self.home / f"bundled-{output}.png"
            initial.write_bytes(contents)
            self.write(output, initial)
            self.image(f"{contents.decode()}.png", contents=contents)
        self.image("A-copy.png", contents=b"A")

        self.rotate()

        after = [path.read_bytes() for path in self.assignments()]
        self.assertCountEqual(after, before)
        self.assertTrue(all(old != new for old, new in zip(before, after, strict=True)))

    def test_two_images_keep_both_in_use_when_all_monitors_start_alike(self):
        a, b = (self.image(name) for name in ("A.png", "B.png"))
        for output in OUTPUTS:
            self.write(output, a)

        self.rotate()

        self.assertCountEqual(self.assignments(), [a, b, b])

    def test_deleted_image_and_disconnected_primary(self):
        a, b, c = (self.image(name) for name in ("A.png", "B.png", "C.png"))
        self.write(PRIMARY, b)
        self.write(LG, a)
        self.write(ACER, c)
        a.unlink()

        cli = self.rotate((*OUTPUTS, "unknown"), after_lock=(LG, ACER, "unknown"))

        self.assertEqual(self.assignments(), [b, c, b])
        cli.assert_not_called()

    def test_one_image_and_default_state_path(self):
        self.state = self.home / ".local/state/caelestia/wallpaper"
        a = self.image("A.png")
        cli = self.rotate(default_state=True)

        self.assertEqual(self.assignments(), [a] * 3)
        self.assertEqual(cli.call_count, 1)
        cli = self.rotate(default_state=True)
        cli.assert_not_called()

    def test_empty_collection_keeps_saved_assignments(self):
        a = self.image("A.png")
        self.write(PRIMARY, a)
        a.unlink()

        cli = self.rotate((PRIMARY,))

        self.assertEqual(self.assignments((PRIMARY,)), [a])
        cli.assert_not_called()


if __name__ == "__main__":
    unittest.main()
