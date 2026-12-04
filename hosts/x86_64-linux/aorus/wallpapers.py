"""Choose and rotate Caelestia wallpapers for AORUS's connected displays."""

import argparse
import fcntl
from itertools import product
import json
import os
from pathlib import Path
import random
import subprocess
import tempfile

HOME = Path.home()
STATE = Path(os.environ.get("XDG_STATE_HOME") or HOME / ".local/state") / "caelestia"
COLLECTION = HOME / ".local/share/wallpapers/community"
PRIMARY = "DP-2"
DISPLAYS = {PRIMARY: "Dell G3223D", "HDMI-A-1": "LG Ultrawide", "DP-1": "Acer V277"}
EXTENSIONS = {".jpeg", ".jpg", ".png", ".webp", ".tiff", ".tif", ".gif"}


def active_displays():
    if not os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        raise RuntimeError("Open Monitor Wallpapers from the Hyprland session.")
    monitors = json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"]))
    active = {monitor["name"] for monitor in monitors}
    return [output for output in DISPLAYS if output in active]


def state_file(output):
    if output == PRIMARY:
        return STATE / "wallpaper/path.txt"
    return STATE / "wallpaper/outputs" / f"{output}.txt"


def current_wallpaper(output):
    try:
        return Path(state_file(output).read_text().strip())
    except FileNotFoundError:
        return None


def valid_image(path):
    return path.suffix.lower() in EXTENSIONS and path.is_file()


def set_wallpaper(output, path):
    if output == PRIMARY:
        subprocess.run(
            ["caelestia", "wallpaper", "-f", str(path)], check=True,
            env={**os.environ, "XDG_STATE_HOME": str(STATE.parent)},
        )
        return

    destination = state_file(output)
    with tempfile.NamedTemporaryFile(
        mode="w", dir=destination.parent, delete=False
    ) as temporary:
        temp_path = Path(temporary.name)
        try:
            temporary.write(str(path))
            temporary.flush()
            temp_path.replace(destination)
        finally:
            temp_path.unlink(missing_ok=True)


def choose(*args):
    result = subprocess.run(["zenity", *args], text=True, stdout=subprocess.PIPE)
    if result.returncode == 1:
        return None
    result.check_returncode()
    return result.stdout.removesuffix("\n")


def select_wallpaper(outputs):
    rows = [value for output in outputs for value in (output, DISPLAYS[output])]
    output = choose(
        "--list", "--title=Monitor Wallpapers", "--text=Select a monitor",
        "--column=Output", "--column=Display", "--height=290", *rows,
    )
    if output is None:
        return None

    path = choose(
        "--file-selection", f"--title=Choose wallpaper for {DISPLAYS[output]}",
        f"--filename={COLLECTION}/", "--file-filter=Images | "
        + " ".join(f"*{ext} *{ext.upper()}" for ext in sorted(EXTENSIONS)),
    )
    if path is None:
        return None
    image = Path(path).resolve()
    if not valid_image(image):
        raise ValueError("Select a supported image file.")
    return output, image


def rotate(outputs):
    images = list({path.resolve() for path in COLLECTION.rglob("*") if valid_image(path)})
    if not images:
        return

    current = [current_wallpaper(output) for output in outputs]
    in_use = set(current)
    random.shuffle(images)
    images.sort(key=in_use.__contains__)
    # One extra candidate lets every display exclude its current image.
    candidates = images[:len(outputs) + 1]
    assignments = max(
        product(candidates, repeat=len(outputs)),
        key=lambda assignment: (
            len(set(assignment)),
            sum(image != old for image, old in zip(assignment, current, strict=True)),
            sum(image not in in_use for image in assignment),
        ),
    )
    failures = []
    for output, old, image in zip(outputs, current, assignments, strict=True):
        if image == old:
            continue
        try:
            set_wallpaper(output, image)
        except (OSError, subprocess.CalledProcessError) as error:
            failures.append(f"{output}: {error}")
    if failures:
        raise RuntimeError("\n".join(failures))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rotate", action="store_true")
    args = parser.parse_args()

    try:
        outputs = active_displays()
        if not outputs:
            return
        selection = None if args.rotate else select_wallpaper(outputs)
        if not args.rotate and selection is None:
            return

        directory = state_file("DP-1").parent
        directory.mkdir(parents=True, mode=0o700, exist_ok=True)
        with (directory / "update.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            outputs = active_displays()
            if args.rotate and outputs:
                rotate(outputs)
            elif selection:
                output, image = selection
                if output not in outputs:
                    raise RuntimeError(f"{output} was disconnected.")
                set_wallpaper(output, image)
    except (OSError, RuntimeError, ValueError, subprocess.CalledProcessError) as error:
        if not args.rotate:
            subprocess.run(
                ["zenity", "--error", "--title=Monitor Wallpapers", f"--text={error}"],
                check=False,
            )
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
