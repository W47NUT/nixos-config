#!/usr/bin/env python3
"""Run the patched Caelestia bar's mouse routing through Qt Quick Test.

Usage: python3 -B tests/test-audio-popout.py <patched shell QML directory> [qmltestrunner]
"""

import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


shell = Path(sys.argv[1])
runner = sys.argv[2] if len(sys.argv) > 2 else "qmltestrunner"
bar = (shell / "modules/bar/Bar.qml").read_text()
wrapper = (shell / "modules/bar/BarWrapper.qml").read_text()
interactions = (shell / "modules/drawers/Interactions.qml").read_text()

# Use the actual handlers with stand-ins for the bar layout, settings and audio
# backend so the test can drive real mouse events without a compositor or PipeWire.
source = Path(__file__).with_name("tst_audio-popout.qml").read_text()
for placeholder, text, pattern in (
    ("BAR_FUNCTIONS", bar, r"(?ms)^    function closeTray\(.*?(?=^    spacing:)"),
    ("WRAPPER_FUNCTIONS", wrapper, r"(?ms)^    function checkPopout\(.*?^    }\n\n    function handleWheel\(.*?^    }"),
    ("WHEEL_HANDLER", interactions, r"(?ms)^    function onWheel\(.*?^    }"),
    ("CLICK_HANDLER", interactions, r"(?ms)^    onClicked:.*?^    }"),
    ("HOVER_ROUTE", interactions, r"(?m)^            bar\.checkPopout\(y[^\n]*"),
):
    match = re.search(pattern, text)
    source = source.replace(placeholder, match[0] if match else "")

with tempfile.TemporaryDirectory(prefix="caelestia-audio-test-") as tmp:
    path = Path(tmp)
    (path / "tst_audio.qml").write_text(source)
    shutil.copyfile(shell / "components/controls/CustomMouseArea.qml", path / "CustomMouseArea.qml")
    (path / "qmldir").write_text("singleton Config 1.0 Config.qml\nsingleton Audio 1.0 Audio.qml\n")
    (path / "Config.qml").write_text("""pragma Singleton
import QtQuick
QtObject {
    property bool hoverPopouts: false
    readonly property var bar: ({
        popouts: {statusIcons: hoverPopouts},
        tray: {compact: false},
        scrollActions: {volume: true}
    })
}
""")
    (path / "Audio.qml").write_text("""pragma Singleton
import QtQuick
QtObject {
    property int volumeSteps: 0
    function incrementVolume() { volumeSteps++; }
    function decrementVolume() { volumeSteps--; }
}
""")
    subprocess.run([runner, "-input", str(path / "tst_audio.qml")],
                   env={**os.environ, "QT_QPA_PLATFORM": "offscreen"}, check=True)
