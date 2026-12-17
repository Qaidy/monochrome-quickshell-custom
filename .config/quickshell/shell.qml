import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

ShellRoot {
    id: root

    property bool wifiOpen: false
    property bool btOpen: false

    property int wifiSignal: 0
    property bool wifiConnected: false

    property int volumeLevel: 0
    property bool volumeMuted: false
    property int batteryLevel: 0
    property bool batteryCharging: false
    property string activeWindow: "Desktop"
    property string currentLayout: "Tiled"

    property string fontFamily: "DepartureMono Nerd Font"
    property int fontSize: 14

    property color colBg: "#050505"
    property color colFg: "#eeeeee"
    property color colActive: "#eeeeee"
    property color colAccent: "#aaaaaa"
    property color colMuted: "#555555"
    property color colBorder: "#444444"

    Process {
        id: volumeProcess

        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]

        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/Volume:\s*([\d.]+)/)
                if (match)
                    root.volumeLevel = Math.round(Number(match[1]) * 100)
                root.volumeMuted = text.indexOf("[MUTED]") !== -1
            }
        }

        Component.onCompleted: running = true
    }

    Process {
        id: batteryProcess

        command: [
            "sh", "-c",
            "cap=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null); " +
            "status=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null); " +
            "printf '%s\\n%s\\n' \"${cap:-0}\" \"${status:-Unknown}\""
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")

                if (lines.length >= 1) {
                    const n = parseInt(lines[0])
                    if (!isNaN(n))
                        root.batteryLevel = n
                }

                if (lines.length >= 2) {
                    const s = lines[1].trim()
                    root.batteryCharging = (s === "Charging" || s === "Full")
                }
            }
        }

        Component.onCompleted: running = true
    }

    Process {
        id: wifiStatusProcess

        command: [
            "sh", "-c",
            "radio=$(nmcli radio wifi 2>/dev/null); " +
            "sig=$(nmcli -t -f ACTIVE,SIGNAL dev wifi list --rescan no 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'); " +
            "printf '%s\\n%s\\n' \"$radio\" \"$sig\""
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                const radio = lines.length >= 1 ? lines[0].trim() : ""
                const sig = lines.length >= 2 ? lines[1].trim() : ""
                root.wifiConnected = (radio === "enabled" && sig !== "")
                const n = parseInt(sig)
                root.wifiSignal = isNaN(n) ? 0 : n
            }
        }

        Component.onCompleted: running = true
    }

    Process {
        id: windowProcess

        command: [
            "sh", "-c",
            "hyprctl activewindow -j | jq -r '.title // empty'"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()
                root.activeWindow = value || "Desktop"
            }
        }

        Component.onCompleted: running = true
    }

    Process {
        id: layoutProcess

        command: [
            "sh", "-c",
            "hyprctl activewindow -j | jq -r 'if .floating then \"Floating\" elif .fullscreen == 1 then \"Fullscreen\" else \"Tiled\" end'"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()

                if (value)
                    root.currentLayout = value
            }
        }

        Component.onCompleted: running = true
    }

    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {
            if (!volumeProcess.running)
                volumeProcess.running = true
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true

        onTriggered: {
            if (!batteryProcess.running)
                batteryProcess.running = true
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true

        onTriggered: {
            if (!wifiStatusProcess.running)
                wifiStatusProcess.running = true
        }
    }

    Timer {
        interval: 500
        running: true
        repeat: true

        onTriggered: {
            if (!windowProcess.running)
                windowProcess.running = true

            if (!layoutProcess.running)
                layoutProcess.running = true
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (!windowProcess.running)
                windowProcess.running = true

            if (!layoutProcess.running)
                layoutProcess.running = true
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar

            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: 38
            color: root.colBg

            margins {
                top: 0
                bottom: 0
                left: 0
                right: 0
            }

            Rectangle {
                anchors.fill: parent
                color: root.colBg

                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    Item {
                        width: 6
                    }

                    Text {
                        text: ""
                        color: root.colActive

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize + 2
                        font.bold: true

                        Layout.preferredWidth: 24
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item {
                        width: 6
                    }

                    Repeater {
                        model: {
                            var maxId = 5
                            var list = Hyprland.workspaces.values
                            for (var i = 0; i < list.length; i++) {
                                var id = list[i].id
                                if (id > 0 && id > maxId)
                                    maxId = id
                            }
                            return maxId
                        }

                        Rectangle {
                            required property int index

                            Layout.preferredWidth: 22
                            Layout.preferredHeight: bar.height

                            color: "transparent"

                            readonly property var workspace:
                                Hyprland.workspaces.values.find(
                                    ws => ws.id === index + 1
                                ) ?? null

                            readonly property bool isActive:
                                Hyprland.focusedWorkspace?.id === index + 1

                            readonly property bool hasWindows:
                                workspace !== null

                            Text {
                                anchors.centerIn: parent
                                text: parent.index + 1

                                color: parent.isActive
                                    ? root.colActive
                                    : parent.hasWindows
                                        ? root.colAccent
                                        : root.colMuted

                                font.family: root.fontFamily
                                font.pixelSize: root.fontSize
                                font.bold: parent.isActive
                            }

                            Rectangle {
                                width: 10
                                height: 2

                                anchors {
                                    horizontalCenter: parent.horizontalCenter
                                    bottom: parent.bottom
                                }

                                color: parent.isActive
                                    ? root.colActive
                                    : "transparent"
                            }

                            MouseArea {
                                anchors.fill: parent

                                onClicked: {
                                    Hyprland.dispatch(
                                        "workspace " + (parent.index + 1)
                                    )
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.leftMargin: 6
                        Layout.rightMargin: 6
                        Layout.alignment: Qt.AlignVCenter

                        color: root.colBorder
                    }

                    Text {
                        text: root.currentLayout
                        color: root.colAccent

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize

                        Layout.rightMargin: 8
                    }

                    Text {
                        text: root.activeWindow
                        color: root.colFg

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize

                        Layout.leftMargin: 4
                        Layout.fillWidth: true

                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        text: {
                            if (root.volumeMuted || root.volumeLevel === 0)
                                return "󰖁 " + root.volumeLevel + "%"
                            if (root.volumeLevel < 35)
                                return "󰕿 " + root.volumeLevel + "%"
                            if (root.volumeLevel < 70)
                                return "󰖀 " + root.volumeLevel + "%"
                            return "󰕾 " + root.volumeLevel + "%"
                        }
                        color: (root.volumeMuted || root.volumeLevel === 0) ? root.colMuted : root.colFg

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize
                        font.bold: true

                        Layout.leftMargin: 6
                        Layout.rightMargin: 8
                    }

                    Text {
                        text: {
                            var icon = "󰁹"
                            if (root.batteryLevel <= 10) icon = "󰁺"
                            else if (root.batteryLevel <= 20) icon = "󰁻"
                            else if (root.batteryLevel <= 30) icon = "󰁼"
                            else if (root.batteryLevel <= 40) icon = "󰁽"
                            else if (root.batteryLevel <= 50) icon = "󰁾"
                            else if (root.batteryLevel <= 60) icon = "󰁿"
                            else if (root.batteryLevel <= 70) icon = "󰂀"
                            else if (root.batteryLevel <= 80) icon = "󰂁"
                            else if (root.batteryLevel <= 90) icon = "󰂂"
                            if (root.batteryCharging) icon = "󰂄"
                            return icon + " " + root.batteryLevel + "%"
                        }
                        color: root.batteryLevel <= 15 && !root.batteryCharging ? "#ff6666" : root.colFg

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize
                        font.bold: true

                        Layout.rightMargin: 8
                    }

                    Text {
                        id: wifiButton
                        text: {
                            if (!root.wifiConnected)
                                return "󰤭"
                            if (root.wifiSignal >= 75)
                                return "󰤨"
                            if (root.wifiSignal >= 50)
                                return "󰤥"
                            if (root.wifiSignal >= 25)
                                return "󰤢"
                            return "󰤟"
                        }
                        color: root.wifiOpen ? root.colActive : (root.wifiConnected ? root.colAccent : root.colMuted)

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize

                        Layout.rightMargin: 8
                        Layout.alignment: Qt.AlignVCenter

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.wifiOpen = !root.wifiOpen
                                if (root.wifiOpen)
                                    root.btOpen = false
                            }
                        }
                    }

                    Text {
                        id: btButton
                        text: "󰂯"
                        color: root.btOpen ? root.colActive : root.colAccent

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize

                        Layout.rightMargin: 8
                        Layout.alignment: Qt.AlignVCenter

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.btOpen = !root.btOpen
                                if (root.btOpen)
                                    root.wifiOpen = false
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.rightMargin: 8
                        Layout.alignment: Qt.AlignVCenter

                        color: root.colBorder
                    }

                    Text {
                        id: clock

                        function update() {
                            text = Qt.formatDateTime(
                                new Date(),
                                "ddd, MMM dd - HH:mm"
                            )
                        }

                        Component.onCompleted: update()

                        color: root.colActive

                        font.family: root.fontFamily
                        font.pixelSize: root.fontSize
                        font.bold: true

                        Layout.rightMargin: 8

                        Timer {
                            interval: 1000
                            running: true
                            repeat: true
                            onTriggered: clock.update()
                        }
                    }

                    Item {
                        width: 5
                    }
                }
            }
        }
    }


    WifiMenu {
        id: wifiMenu
        opened: root.wifiOpen
    }

    BluetoothMenu {
        id: btMenu
        opened: root.btOpen
    }
}
