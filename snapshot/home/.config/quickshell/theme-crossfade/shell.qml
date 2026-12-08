pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    property string captureDir: Quickshell.env("DMS_THEME_CROSSFADE_DIR") || ""
    property int readyScreens: 0
    property real fadeOpacity: 1
    property bool switching: false

    function switchTheme() {
        if (switching)
            return;
        switching = true;
        themeToggle.running = true;
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: overlay
            required property var modelData
            screen: modelData
            anchors {
                left: true
                right: true
                top: true
                bottom: true
            }
            exclusionMode: ExclusionMode.Ignore
            focusable: false
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "dms-theme-crossfade"

            Image {
                anchors.fill: parent
                source: "file://" + root.captureDir + "/" + encodeURIComponent(overlay.modelData.name) + ".jpg"
                fillMode: Image.Stretch
                smooth: true
                opacity: root.fadeOpacity
                onStatusChanged: {
                    if (status === Image.Ready) {
                        root.readyScreens++;
                        if (root.readyScreens === Quickshell.screens.length)
                            settle.start();
                    }
                }
            }
        }
    }

    Timer {
        id: settle
        interval: 80
        onTriggered: root.switchTheme()
    }

    // A failed image load must never leave the theme shortcut unresponsive.
    Timer {
        interval: 1200
        running: true
        onTriggered: root.switchTheme()
    }

    Process {
        id: themeToggle
        command: ["dms", "ipc", "call", "theme", "toggle"]
        onExited: revealDelay.start()
    }

    Timer {
        id: revealDelay
        interval: 130
        onTriggered: fade.start()
    }

    NumberAnimation {
        id: fade
        target: root
        property: "fadeOpacity"
        to: 0
        duration: 400
        easing.type: Easing.InOutCubic
        onFinished: Qt.quit()
    }
}
