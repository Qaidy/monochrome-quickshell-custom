import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    WlrLayershell.keyboardFocus: (opened && pendingSsid !== "") ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property bool opened: false
    property var items: []
    property string pendingSsid: ""
    property string status: ""
    property bool busy: false
    property string wifiRadio: "enabled"

    visible: opened
    exclusionMode: ExclusionMode.Ignore

    implicitWidth: 340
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
        if (!radioProc.running)
            radioProc.running = true
    }

    onOpenedChanged: {
        if (opened) {
            pendingSsid = ""
            status = ""
            refresh()
        }
    }

    Process {
        id: listProc
        command: ["/home/qrh/.local/bin/qs-wifi-list"]

        stdout: StdioCollector {
            onStreamFinished: {
                var out = []
                var lines = text.split("\n")

                for (var i = 0; i < lines.length; i++) {
                    if (!lines[i])
                        continue
                    var p = lines[i].split("\u001f")
                    if (p.length < 5)
                        continue
                    out.push({
                        inuse: p[0].indexOf("*") >= 0,
                        ssid: p[1],
                        signal: parseInt(p[2]) || 0,
                        security: p[3].trim(),
                        saved: p[4] === "1"
                    })
                }

                out.sort(function(a, b) {
                    if (a.inuse !== b.inuse) return a.inuse ? -1 : 1
                    if (a.saved !== b.saved) return a.saved ? -1 : 1
                    return b.signal - a.signal
                })

                root.items = out
            }
        }
    }

    Process {
        id: radioProc
        command: ["sh", "-c", "nmcli -t radio wifi"]

        stdout: StdioCollector {
            onStreamFinished: root.wifiRadio = text.trim()
        }
    }

    Process {
        id: connectProc

        property string ssid: ""
        property string pass: ""

        command: pass.length > 0
            ? ["/home/qrh/.local/bin/qs-wifi-connect", ssid, pass]
            : ["/home/qrh/.local/bin/qs-wifi-connect", ssid]

        stdout: StdioCollector {
            onStreamFinished: {
                var r = text.trim()

                if (r === "OK") {
                    root.status = "connected to " + connectProc.ssid
                    root.pendingSsid = ""
                    root.refresh()
                } else if (r === "PASS") {
                    root.pendingSsid = connectProc.ssid
                    root.status = "password needed"
                } else {
                    root.status = r.replace(/^ERR:/, "")
                }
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

    function clickNetwork(n) {
        if (n.inuse || busy)
            return
        status = ""
        busy = true
        pendingSsid = ""
        connectProc.ssid = n.ssid
        connectProc.pass = ""
        connectProc.running = true
    }

    function submitPassword() {
        if (!pendingSsid)
            return
        busy = true
        connectProc.ssid = pendingSsid
        connectProc.pass = passField.text
        connectProc.running = true
    }

    function toggleRadio() {
        toggleProc.command = ["nmcli", "radio", "wifi", wifiRadio === "enabled" ? "off" : "on"]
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
                    text: "wifi."
                    color: "#ffffff"
                    font.family: "DepartureMono Nerd Font"
                    font.pixelSize: 15
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: root.wifiRadio === "enabled" ? "[on]" : "[off]"
                    color: root.wifiRadio === "enabled" ? "#eeeeee" : "#555555"
                    font.family: "DepartureMono Nerd Font"
                    font.pixelSize: 11

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.toggleRadio()
                    }
                }

                Text {
                    text: "  ↻"
                    color: "#888888"
                    font.family: "DepartureMono Nerd Font"
                    font.pixelSize: 13

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.refresh()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#333333"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6
                visible: root.pendingSsid !== ""

                Text {
                    Layout.fillWidth: true
                    text: "password for " + root.pendingSsid
                    color: "#aaaaaa"
                    font.family: "DepartureMono Nerd Font"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 30
                    color: "#0b0b0b"
                    border.width: 1
                    border.color: "#292929"

                    TextInput {
                        id: passField
                        anchors.fill: parent
                        anchors.margins: 8
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: "#eeeeee"
                        font.family: "DepartureMono Nerd Font"
                        font.pixelSize: 12
                        focus: root.pendingSsid !== ""
                        onAccepted: root.submitPassword()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Text {
                        text: "[ connect ]"
                        color: "#eeeeee"
                        font.family: "DepartureMono Nerd Font"
                        font.pixelSize: 12

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.submitPassword()
                        }
                    }

                    Text {
                        text: "[ cancel ]"
                        color: "#888888"
                        font.family: "DepartureMono Nerd Font"
                        font.pixelSize: 12

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.pendingSsid = ""
                                passField.text = ""
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: root.status !== "" || root.busy
                text: root.busy ? "connecting…" : root.status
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

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 8

                        Text {
                            text: modelData.signal > 66 ? "󰤨" : modelData.signal > 33 ? "󰤥" : "󰤟"
                            color: modelData.inuse ? "#ffffff" : "#aaaaaa"
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 13
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.ssid
                            color: modelData.inuse ? "#ffffff" : "#eeeeee"
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }

                        Text {
                            text: (modelData.security === "" || modelData.security === "--") ? "" : "󰌾"
                            color: "#666666"
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 11
                        }

                        Text {
                            text: modelData.inuse ? "connected" : (modelData.saved ? "saved" : "")
                            color: modelData.inuse ? "#ffffff" : "#666666"
                            font.family: "DepartureMono Nerd Font"
                            font.pixelSize: 10
                        }
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clickNetwork(modelData)
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: root.items.length === 0
                text: "no networks found"
                color: "#555555"
                font.family: "DepartureMono Nerd Font"
                font.pixelSize: 11
            }
        }
    }
}
