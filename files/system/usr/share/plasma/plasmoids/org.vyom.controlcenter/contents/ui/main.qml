import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    property bool wifiOn: true
    property string wifiName: "Connected"
    property bool btOn: false
    property string btName: "Off"
    property bool airplaneOn: false
    property bool nightLightOn: false
    property bool dndOn: false
    property string powerMode: "balanced"
    property int volumePct: 70
    property int brightnessPct: 85
    property int batteryPct: 100
    property string mediaTitle: "No Media Playing"
    property string mediaArtist: "Vyom Audio Engine"
    property bool mediaPlaying: false

    switchWidth: Kirigami.Units.gridUnit * 16
    switchHeight: Kirigami.Units.gridUnit * 20

    Plasma5Support.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            var stdout = (data["stdout"] || "").trim()
            if (sourceName.indexOf("vyom-cc-poll") !== -1 && stdout.length > 0) {
                var lines = stdout.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var idx = lines[i].indexOf("=")
                    if (idx === -1) continue
                    var k = lines[i].slice(0, idx)
                    var v = lines[i].slice(idx + 1)
                    if (k === "WIFI_ON") root.wifiOn = (v === "1")
                    else if (k === "WIFI_NAME") root.wifiName = v
                    else if (k === "BT_ON") root.btOn = (v === "1")
                    else if (k === "BT_NAME") root.btName = v
                    else if (k === "AIRPLANE") root.airplaneOn = (v === "1")
                    else if (k === "NIGHT") root.nightLightOn = (v === "1")
                    else if (k === "DND") root.dndOn = (v === "1")
                    else if (k === "POWER") root.powerMode = v
                    else if (k === "VOL") root.volumePct = Math.max(0, Math.min(100, parseInt(v) || 0))
                    else if (k === "BRIGHT") root.brightnessPct = Math.max(5, Math.min(100, parseInt(v) || 85))
                    else if (k === "BAT") root.batteryPct = Math.max(0, Math.min(100, parseInt(v) || 100))
                    else if (k === "MEDIA_TITLE") root.mediaTitle = v
                    else if (k === "MEDIA_ARTIST") root.mediaArtist = v
                    else if (k === "MEDIA_PLAYING") root.mediaPlaying = (v === "1")
                }
            }
            disconnectSource(sourceName)
        }
        function runCmd(cmd) {
            connectSource(cmd)
        }
    }

    function pollState() {
        execSource.runCmd("/usr/bin/vyom-cc-helper poll # vyom-cc-poll")
    }

    Timer {
        interval: root.expanded ? 2000 : 12000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.pollState()
    }

    onExpandedChanged: {
        if (expanded) root.pollState()
    }

    compactRepresentation: MouseArea {
        id: compactArea
        implicitWidth: pillRow.implicitWidth + 24
        implicitHeight: parent ? parent.height : 36
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Rectangle {
            anchors.centerIn: parent
            width: pillRow.implicitWidth + 20
            height: Math.min(parent.height - 6, 34)
            radius: height / 2
            color: compactArea.containsMouse ? Qt.rgba(0.18, 0.19, 0.28, 0.85) : Qt.rgba(0.09, 0.10, 0.16, 0.72)
            border.width: 1
            border.color: root.expanded ? "#E8BC6C" : (compactArea.containsMouse ? "#9C7CFF" : Qt.rgba(0.92, 0.78, 0.50, 0.28))

            Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }

            RowLayout {
                id: pillRow
                anchors.centerIn: parent
                spacing: 8

                Kirigami.Icon {
                    source: root.wifiOn ? "network-wireless-signal-excellent-symbolic" : "network-wireless-offline-symbolic"
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                }
                Kirigami.Icon {
                    source: root.volumePct === 0 ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic"
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                }
                PlasmaComponents.Label {
                    text: root.batteryPct + "%"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: "#EEF0FA"
                }
            }
        }
    }

    fullRepresentation: Item {
        id: drawerRoot
        Layout.preferredWidth: 360
        Layout.preferredHeight: 590
        Layout.minimumWidth: 340
        Layout.minimumHeight: 540

        Rectangle {
            id: cardSurface
            anchors.fill: parent
            anchors.margins: 6
            radius: 20
            color: Qt.rgba(0.07, 0.08, 0.13, 0.90)
            border.width: 1
            border.color: Qt.rgba(0.91, 0.74, 0.43, 0.34)
            scale: root.expanded ? 1.0 : 0.94
            opacity: root.expanded ? 1.0 : 0.0

            Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        text: "CONTROL CENTER"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.4
                        color: "#E8BC6C"
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        radius: 10
                        color: Qt.rgba(0.14, 0.16, 0.24, 0.85)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.08)
                        implicitWidth: batLabel.implicitWidth + 16
                        implicitHeight: 24
                        PlasmaComponents.Label {
                            id: batLabel
                            anchors.centerIn: parent
                            text: "Vyom v1.3  •  " + root.batteryPct + "%"
                            font.pixelSize: 11
                            color: "#D8DCF0"
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: 10
                    columnSpacing: 10

                    Repeater {
                        model: [
                            { id: "wifi", title: root.wifiOn ? root.wifiName : "Wi-Fi", sub: root.wifiOn ? "Active" : "Off", icon: "network-wireless-signal-excellent-symbolic", active: root.wifiOn },
                            { id: "bt", title: root.btOn ? root.btName : "Bluetooth", sub: root.btOn ? "Enabled" : "Off", icon: "preferences-system-bluetooth-symbolic", active: root.btOn },
                            { id: "night", title: "Night Light", sub: root.nightLightOn ? "Warm On" : "Off", icon: "redshift-status-on", active: root.nightLightOn },
                            { id: "dnd", title: "Do Not Disturb", sub: root.dndOn ? "Silenced" : "Off", icon: "notifications-disabled-symbolic", active: root.dndOn },
                            { id: "airplane", title: "Airplane Mode", sub: root.airplaneOn ? "On" : "Off", icon: "airplane-mode-symbolic", active: root.airplaneOn },
                            { id: "power", title: "Power Mode", sub: root.powerMode, icon: "speedometer", active: root.powerMode === "performance" }
                        ]

                        delegate: MouseArea {
                            id: tileMouse
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 62
                            hoverEnabled: true
                            onClicked: {
                                execSource.runCmd("/usr/bin/vyom-cc-helper toggle " + tileMouse.modelData.id)
                                pollDelay.restart()
                            }

                            Rectangle {
                                anchors.fill: parent
                                radius: 14
                                scale: tileMouse.pressed ? 0.96 : 1.0
                                color: tileMouse.modelData.active ? Qt.rgba(0.24, 0.21, 0.19, 0.72) : (tileMouse.containsMouse ? Qt.rgba(0.16, 0.18, 0.28, 0.85) : Qt.rgba(0.12, 0.14, 0.22, 0.78))
                                border.width: tileMouse.modelData.active ? 1.4 : 1
                                border.color: tileMouse.modelData.active ? "#E8BC6C" : Qt.rgba(0.66, 0.56, 0.98, 0.22)

                                Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: 180 } }
                                Behavior on border.color { ColorAnimation { duration: 180 } }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 10

                                    Rectangle {
                                        Layout.preferredWidth: 32
                                        Layout.preferredHeight: 32
                                        radius: 10
                                        color: tileMouse.modelData.active ? Qt.rgba(0.91, 0.74, 0.43, 0.20) : Qt.rgba(0.60, 0.48, 0.98, 0.14)
                                        Kirigami.Icon {
                                            anchors.centerIn: parent
                                            width: 18
                                            height: 18
                                            source: tileMouse.modelData.icon
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        PlasmaComponents.Label {
                                            Layout.fillWidth: true
                                            text: tileMouse.modelData.title
                                            elide: Text.ElideRight
                                            font.pixelSize: 12
                                            font.weight: Font.Medium
                                            color: tileMouse.modelData.active ? "#FFF4DF" : "#E4E7F5"
                                        }
                                        PlasmaComponents.Label {
                                            Layout.fillWidth: true
                                            text: tileMouse.modelData.sub
                                            elide: Text.ElideRight
                                            font.pixelSize: 10
                                            color: tileMouse.modelData.active ? "#E8BC6C" : "#969DB8"
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 62
                    radius: 14
                    color: Qt.rgba(0.12, 0.14, 0.22, 0.80)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.08)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            PlasmaComponents.Label { text: "Volume"; font.pixelSize: 12; color: "#E6E9F6" }
                            Item { Layout.fillWidth: true }
                            PlasmaComponents.Label { text: root.volumePct + "%"; font.pixelSize: 12; font.weight: Font.Medium; color: "#F2CA7E" }
                        }

                        Item {
                            id: volTrack
                            Layout.fillWidth: true
                            Layout.preferredHeight: 14

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: 6
                                radius: 3
                                color: Qt.rgba(0.24, 0.26, 0.38, 0.85)
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(8, parent.width * (root.volumePct / 100.0))
                                height: 6
                                radius: 3
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: "#8C6FF7" }
                                    GradientStop { position: 0.65; color: "#D9B296" }
                                    GradientStop { position: 1.0; color: "#F4CE82" }
                                }
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                x: Math.max(0, Math.min(parent.width - width, parent.width * (root.volumePct / 100.0) - width / 2))
                                width: 14
                                height: 14
                                radius: 7
                                color: "#FCE3AE"
                                border.width: 2
                                border.color: "#141624"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPressed: (mouse) => updateVol(mouse.x)
                                onPositionChanged: (mouse) => { if (pressed) updateVol(mouse.x) }
                                function updateVol(mx) {
                                    var pct = Math.round(Math.max(0, Math.min(100, (mx / volTrack.width) * 100)))
                                    root.volumePct = pct
                                    execSource.runCmd("/usr/bin/vyom-cc-helper volume " + pct)
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 62
                    radius: 14
                    color: Qt.rgba(0.12, 0.14, 0.22, 0.80)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.08)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            PlasmaComponents.Label { text: "Brightness"; font.pixelSize: 12; color: "#E6E9F6" }
                            Item { Layout.fillWidth: true }
                            PlasmaComponents.Label { text: root.brightnessPct + "%"; font.pixelSize: 12; font.weight: Font.Medium; color: "#F2CA7E" }
                        }

                        Item {
                            id: brTrack
                            Layout.fillWidth: true
                            Layout.preferredHeight: 14

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: 6
                                radius: 3
                                color: Qt.rgba(0.24, 0.26, 0.38, 0.85)
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(8, parent.width * (root.brightnessPct / 100.0))
                                height: 6
                                radius: 3
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: "#8C6FF7" }
                                    GradientStop { position: 0.65; color: "#D9B296" }
                                    GradientStop { position: 1.0; color: "#F4CE82" }
                                }
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                x: Math.max(0, Math.min(parent.width - width, parent.width * (root.brightnessPct / 100.0) - width / 2))
                                width: 14
                                height: 14
                                radius: 7
                                color: "#FCE3AE"
                                border.width: 2
                                border.color: "#141624"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPressed: (mouse) => updateBr(mouse.x)
                                onPositionChanged: (mouse) => { if (pressed) updateBr(mouse.x) }
                                function updateBr(mx) {
                                    var pct = Math.round(Math.max(10, Math.min(100, (mx / brTrack.width) * 100)))
                                    root.brightnessPct = pct
                                    execSource.runCmd("/usr/bin/vyom-cc-helper brightness " + pct)
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    radius: 14
                    color: Qt.rgba(0.11, 0.13, 0.21, 0.82)
                    border.width: 1
                    border.color: Qt.rgba(0.62, 0.50, 0.96, 0.26)

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Kirigami.Icon {
                            source: "multimedia-audio-player"
                            Layout.preferredWidth: 32
                            Layout.preferredHeight: 32
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                text: root.mediaTitle
                                elide: Text.ElideRight
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: "#EEF0FA"
                            }
                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                text: root.mediaArtist
                                elide: Text.ElideRight
                                font.pixelSize: 10
                                color: "#9BA2BE"
                            }
                        }
                        PlasmaComponents.ToolButton {
                            icon.name: root.mediaPlaying ? "media-playback-pause" : "media-playback-start"
                            onClicked: { execSource.runCmd("/usr/bin/vyom-cc-helper media play-pause"); pollDelay.restart() }
                        }
                        PlasmaComponents.ToolButton {
                            icon.name: "media-skip-forward"
                            onClicked: { execSource.runCmd("/usr/bin/vyom-cc-helper media next"); pollDelay.restart() }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        text: "NOTIFICATIONS & SYSTEM"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.2
                        color: "#A4ABC6"
                    }
                    Item { Layout.fillWidth: true }
                    PlasmaComponents.ToolButton {
                        text: "Settings"
                        icon.name: "preferences-system"
                        onClicked: {
                            root.expanded = false
                            execSource.runCmd("systemsettings &")
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 54
                        radius: 12
                        color: Qt.rgba(0.11, 0.13, 0.21, 0.76)
                        border.width: 1
                        border.color: Qt.rgba(0.91, 0.74, 0.43, 0.24)
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.expanded = false
                                execSource.runCmd("konsole --hold -e /usr/bin/vyom-update now &")
                            }
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 10
                            Kirigami.Icon { source: "vyom-update"; Layout.preferredWidth: 26; Layout.preferredHeight: 26 }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                PlasmaComponents.Label { text: "System Updates"; font.pixelSize: 12; font.weight: Font.Medium; color: "#F2E9D6" }
                                PlasmaComponents.Label { text: "Click to check & stage Vyom OS updates"; font.pixelSize: 10; color: "#9BA2BE" }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 54
                        radius: 12
                        color: Qt.rgba(0.11, 0.13, 0.21, 0.76)
                        border.width: 1
                        border.color: Qt.rgba(0.62, 0.50, 0.96, 0.24)
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.expanded = false
                                execSource.runCmd("konsole --hold -e /usr/bin/vyom-doctor &")
                            }
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 10
                            Kirigami.Icon { source: "vyom-doctor"; Layout.preferredWidth: 26; Layout.preferredHeight: 26 }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                PlasmaComponents.Label { text: "System Health & Diagnostics"; font.pixelSize: 12; font.weight: Font.Medium; color: "#EEF0FA" }
                                PlasmaComponents.Label { text: "Inspect OS branding, VFX & runtimes"; font.pixelSize: 10; color: "#9BA2BE" }
                            }
                        }
                    }
                }
            }
        }

        Timer {
            id: pollDelay
            interval: 600
            repeat: false
            onTriggered: root.pollState()
        }
    }
}
