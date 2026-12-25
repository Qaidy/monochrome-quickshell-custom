import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    property bool opened: false
    property var items: []
    property string status: ""
    property bool busy: false
    property string busyText: "connecting…"
    property string btPower: "on"

    visible: opened
    exclusionMode: ExclusionMode.Ignore

    implicitWidth: 390
    implicitHeight: 470

    anchors {
        top: true
        right: true
    }

    margins {
        top: 42
        right: 8
    }

    color: "#050505"

    function refresh() {
        if (!listProc.running)
            listProc.running = true
        if (!powerProc.running)
            powerProc.running = true
    }

    onOpenedChanged: {
        if (opened) {
            status = ""
            refresh()
            scan()
        }
    }

    Timer {
        interval: 15000
        repeat: true
        running: root.opened
        onTriggered: root.refresh()
    }

    function scan() {
        if (!scanProc.running)
            scanProc.running = true
    }

    Process {
        id: listProc
        command: ["/home/qrh/.local/bin/qs-bt-list"]

        stdout: StdioCollector {
            onStreamFinished: {
                var out = []
                var lines = text.split("\n")

                for (var i = 0; i < lines.length; i++) {
                    if (!lines[i])
                        continue
                    var p = lines[i].split("\u001f")
                    if (p.length < 4)
                        continue
                    out.push({
                        mac: p[0],
                        connected: p[1] === "yes",
                        paired: p[2] === "yes",
                        name: p[3],
                        battery: p.length >= 5 && p[4] !== "" ? parseInt(p[4], 10) : -1
                    })
                }

                out.sort(function(a, b) {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1
                    if (a.paired !== b.paired) return a.paired ? -1 : 1
                    return a.name.localeCompare(b.name)
                })

                root.items = out
            }
        }
    }

    Process {
        id: powerProc
        command: ["sh", "-c", "bluetoothctl show | sed -n 's/^[[:space:]]*Powered: //p'"]

        stdout: StdioCollector {
            onStreamFinished: root.btPower = text.trim() === "yes" ? "on" : "off"
        }
    }

    Process {
        id: scanProc
        command: ["bluetoothctl", "--timeout", "8", "scan", "on"]

        onRunningChanged: {
            if (!running)
                root.refresh()
        }
    }

    Process {
        id: connectProc

        property string mac: ""

        command: ["/home/qrh/.local/bin/qs-bt-connect", mac]

        stdout: StdioCollector {
            onStreamFinished: {
                var r = text.trim()
                root.status = r === "OK" ? "connected" : r.replace(/^ERR:/, "")
                root.refresh()
            }
        }

        onRunningChanged: {
            if (!running)
                root.busy = false
        }
    }

    Process {
        id: disconnectProc

        property string mac: ""

        command: ["/home/qrh/.local/bin/qs-bt-disconnect", mac]

        stdout: StdioCollector {
            onStreamFinished: {
                var r = text.trim()
                root.status = r === "OK" ? "disconnected" : r.replace(/^ERR:/, "")
                root.refresh()
            }
        }

        onRunningChanged: {
            if (!running)
                root.busy = false
        }
    }

    Process {
        id: toggleProc

        onRunningChanged: {
            if (!running)
                root.refresh()
        }
    }

    function clickDevice(d) {
        if (d.connected || busy)
            return
        status = ""
        busy = true
        busyText = "connecting…"
        connectProc.mac = d.mac
        connectProc.running = true
    }

    function disconnectDevice(d) {
        if (!d.connected || busy)
            return
        status = ""
        busy = true
        busyText = "disconnecting…"
        disconnectProc.mac = d.mac
        disconnectProc.running = true
    }

    function togglePower() {
        toggleProc.command = ["sh", "-c", "bluetoothctl power " + (btPower === "on" ? "off" : "on")]
        toggleProc.running = true
    }

    Rectangle {
        anchors.fill: parent
        color: "#050505"
        border.width: 1
        border.color: "#444444"

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            color: "transparent"
            border.width: 1
            border.color: "#171717"
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "bluetooth."
                    color: "#ffffff"
                    font.family: "DepartureMono Nerd Font"
                    font.pixelSize: 15
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "scan"
                    color: scanProc.running ? "#555555" : "#888888"
                    font.family: "DepartureMono Nerd Font"
                    font.pixelSize: 11

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.scan()
                    }
                }

                Text {
                    text: "  " + (root.btPower === "on" ? "[on]" : "[off]")
                    color: root.btPower === "on" ? "#eeeeee" : "#555555"
                    font.family: "DepartureMono Nerd Font"
                    font.pixelSize: 11

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.togglePower()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#333333"
            }

            Text {
                Layout.fillWidth: true
                visible: root.status !== "" || root.busy
                text: root.busy ? root.busyText : root.status
                color: "#aaaaaa"
                font.family: "DepartureMono Nerd Font"
                font.pixelSize: 11
                elide: Text.ElideRight
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: root.items
                spacing: 2

                delegate: Rectangle {
                    required property var modelData

                    width: ListView.view.width
                    height: 34
                    color: mouse.containsMouse ? "#101010" : "transparent"

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clickDevice(modelData)
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 8

                        Text {
                            text: "󰂯"
                            color: modelData.connected ? "#ffffff" : "#aaaaaa"
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 13
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: modelData.connected ? "#ffffff" : "#eeeeee"
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }

                        Text {
                            text: (modelData.battery >= 0 ? modelData.battery + "%  " : "") +
                                  (modelData.connected ? "connected" : (modelData.paired ? "paired" : "new"))
                            color: modelData.battery >= 0 && modelData.battery <= 15 ? "#ff6666"
                                 : (modelData.connected ? "#ffffff" : "#666666")
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 10
                        }

                        Text {
                            visible: modelData.connected
                            text: "[disconnect]"
                            color: discMouse.containsMouse ? "#ffffff" : "#999999"
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 10

                            MouseArea {
                                id: discMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.disconnectDevice(modelData)
                            }
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: root.items.length === 0
                text: scanProc.running ? "scanning…" : "no devices"
                color: "#555555"
                font.family: "DepartureMono Nerd Font"
                font.pixelSize: 11
            }
        }
    }
}
