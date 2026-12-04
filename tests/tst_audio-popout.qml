import QtQuick
import QtTest
import "."

Item {
    id: fixture
    width: 160
    height: 120

    QtObject {
        id: popoutState
        property bool isDetached
        property bool hasCurrent
        property string currentName
        property real currentCenter
    }

    component Tray: Item {}
    component EntryWrapper: Item { property string entryId; property Item item }
    component StatusIcons: Item { property alias items: icons; Item { id: icons; anchors.fill: parent } }

    component Bar: Item {
        id: root
        property var screen: ({height: 100})
        property QtObject popouts: popoutState

        BAR_FUNCTIONS

        QtObject { id: repeater; property int count: 0 }
        EntryWrapper {
            anchors.fill: parent
            entryId: "statusIcons"
            item: StatusIcons {
                anchors.fill: parent
            }

            Component.onCompleted: {
                speaker.parent = item.items;
                otherIcon.parent = item.items;
            }
            Item { id: speaker; width: 30; y: 50; height: 20; implicitHeight: 20; property string name: "audio" }
            Item { id: otherIcon; width: 30; y: 70; height: 20; implicitHeight: 20; property string name: "network" }
        }
    }

    Item {
        id: bar
        implicitWidth: 30
        readonly property var content: ({item: barContent})
        WRAPPER_FUNCTIONS
        Bar { id: barContent; width: parent.implicitWidth; height: fixture.height }
    }

    CustomMouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        property QtObject popouts: popoutState
        property bool fullscreen: false

        WHEEL_HANDLER
        CLICK_HANDLER
        onPositionChanged: event => {
            const y = event.y;
            if (event.x < bar.implicitWidth && !popouts.isDetached) {
                HOVER_ROUTE
            }
        }
    }

    TestCase {
        name: "SpeakerPopout"
        when: windowShown

        function init() {
            Config.hoverPopouts = false;
            Audio.volumeSteps = 0;
            popoutState.hasCurrent = false;
            popoutState.currentName = "";
            popoutState.isDetached = false;
            mouseMove(mouse, 100, 5);
        }

        function test_speakerClick_data() {
            return [{tag: "hover disabled", hover: false}, {tag: "hover enabled", hover: true}];
        }

        function test_speakerClick(data) {
            Config.hoverPopouts = data.hover;
            mouseMove(mouse, 15, 60);
            compare(popoutState.hasCurrent, false, "Hover alone leaves the speaker popout closed");
            mouseClick(mouse, 15, 60, Qt.RightButton);
            compare(popoutState.hasCurrent, false);
            mouseClick(mouse, 15, 60, Qt.LeftButton);
            compare(popoutState.hasCurrent, true, "Left click opens the speaker popout");
            compare(popoutState.currentName, "audio");
            mouseMove(mouse, 15, 61);
            compare(popoutState.hasCurrent, true, "The popout stays open while the pointer moves over the speaker");
        }

        function test_otherStatusIconFollowsHoverPreference() {
            mouseMove(mouse, 15, 80);
            mouseClick(mouse, 15, 80);
            compare(popoutState.hasCurrent, false);
            Config.hoverPopouts = true;
            mouseMove(mouse, 15, 81);
            compare(popoutState.hasCurrent, true);
            compare(popoutState.currentName, "network");
        }

        function test_detachedPanelIgnoresSpeakerClick() {
            popoutState.isDetached = true;
            Config.hoverPopouts = true;
            mouseClick(mouse, 15, 60);
            compare(popoutState.hasCurrent, false);
        }

        function test_speakerScrollBelowMidpoint() {
            mouseWheel(mouse, 15, 60, 0, 120);
            compare(Audio.volumeSteps, 1);
            mouseWheel(mouse, 15, 60, 0, -120);
            compare(Audio.volumeSteps, 0);
            compare(popoutState.hasCurrent, false);
        }
    }
}
