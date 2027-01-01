import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Vyom Control Center"
    toolTipSubText: root.dnd ? "Do Not Disturb active" : "Quick controls, notifications & rollback"

    property int wifi: -1
    property string netName: "Wired"
    property int bt: -1
    property bool night: false
    property bool dnd: false
    property string powerProfile: "balanced"
    property int volume: -1
    property string sinkName: "Default Audio"
    property int brightness: -1
    property int battery: -1
    property string batState: ""
    property string notifStatus: "Active"
    property string mediaTitle: "Nothing playing"
    property string mediaArtist: ""
    property bool mediaPlaying: false
    property string osVersion: "2.5"

    function run(cmd) { exec.connectSource(cmd) }
    function poll() { run("/usr/bin/vyom-cc-helper poll") }
    function helper(args) { run("/usr/bin/vyom-cc-helper " + args); refresh.restart() }

    function powerLabel(p) {
        if (p === "performance") return "Performance"
        if (p === "power-saver") return "Power Saver"
        return "Balanced"
    }

    Plasma5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            if (source === "/usr/bin/vyom-cc-helper poll") {
                var lines = (data["stdout"] || "").split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var at = lines[i].indexOf("=")
                    if (at < 0) continue
                    var k = lines[i].slice(0, at)
                    var v = lines[i].slice(at + 1)
                    if (k === "WIFI") root.wifi = Number(v)
                    else if (k === "NET_NAME") root.netName = v
                    else if (k === "BT") root.bt = Number(v)
                    else if (k === "NIGHT") root.night = v === "1"
                    else if (k === "DND") root.dnd = v === "1"
                    else if (k === "POWER") root.powerProfile = v
                    else if (k === "VOL") root.volume = Number(v)
                    else if (k === "SINK_NAME") root.sinkName = v
                    else if (k === "BRIGHT") root.brightness = Number(v)
                    else if (k === "BAT") root.battery = Number(v)
                    else if (k === "BAT_STATE") root.batState = v
                    else if (k === "NOTIF_STATUS") root.notifStatus = v
                    else if (k === "TITLE") root.mediaTitle = v
                    else if (k === "ARTIST") root.mediaArtist = v
                    else if (k === "PLAYING") root.mediaPlaying = v === "1"
                    else if (k === "OS_VER") root.osVersion = v
                }
            }
            disconnectSource(source)
        }
    }

    Timer {
        interval: root.expanded ? 2000 : 12000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.poll()
    }
    Timer { id: refresh; interval: 650; onTriggered: root.poll() }
    property int pendingVol: -1
    property int pendingBright: -1
    Timer {
        id: volDebounce
        interval: 80
        onTriggered: if (root.pendingVol >= 0) root.run("/usr/bin/vyom-cc-helper volume " + root.pendingVol)
    }
    Timer {
        id: brightDebounce
        interval: 80
        onTriggered: if (root.pendingBright >= 0) root.run("/usr/bin/vyom-cc-helper brightness " + root.pendingBright)
    }
    onExpandedChanged: if (expanded) poll()

    // Sculpted Obsidian & Gold Quick Toggle Tile
    component Tile: Rectangle {
        id: tile
        property string title
        property string subtitle
        property string iconName
        property bool active: false
        property bool available: true
        property color accentColor: "#E8BC6C"
        signal toggled()

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 58
        radius: 13
        opacity: available ? 1 : 0.50
        color: active ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.20)
                      : (tileHover.containsMouse && available ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.045))
        border.width: 1
        border.color: active ? accentColor : Qt.rgba(0.83, 0.69, 0.22, 0.22)

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 9
            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                radius: 16
                color: tile.active ? tile.accentColor : Qt.rgba(1, 1, 1, 0.08)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    source: tile.iconName
                    width: 17; height: 17
                    isMask: true
                    color: tile.active ? "#0D0F18" : "#EEF2FF"
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: tile.title
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: "#EEF2FF"
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: tile.subtitle
                    elide: Text.ElideRight
                    font.pixelSize: 10
                    color: tile.active ? tile.accentColor : "#9EA6C2"
                }
            }
        }
        MouseArea {
            id: tileHover
            anchors.fill: parent
            hoverEnabled: true
            enabled: tile.available
            cursorShape: tile.available ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: tile.toggled()
        }
    }

    // Sleek macOS-inspired Obsidian & Gold Capsule Slider (zero tick marks)
    component CapsuleSlider: Rectangle {
        id: cap
        property string label: ""
        property string iconName: ""
        property int val: 50
        property int minVal: 0
        property int maxVal: 100
        property bool interactive: true
        property string valueText: val + "%"
        property color fillStart: "#C89B3C"
        property color fillEnd: "#F4D37E"
        signal changedVal(int newVal)
        signal iconClicked()

        Layout.fillWidth: true
        Layout.preferredHeight: 46
        radius: 13
        color: Qt.rgba(1, 1, 1, 0.045)
        border.width: 1
        border.color: Qt.rgba(0.83, 0.69, 0.22, 0.22)

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 11
            anchors.rightMargin: 11
            anchors.topMargin: 5
            anchors.bottomMargin: 6
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                PlasmaComponents.Label {
                    text: cap.label
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#B4BCD6"
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    text: cap.valueText
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#E8BC6C"
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                MouseArea {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18
                    cursorShape: Qt.PointingHandCursor
                    onClicked: cap.iconClicked()
                    Kirigami.Icon {
                        anchors.fill: parent
                        source: cap.iconName
                        isMask: true
                        color: "#E8BC6C"
                    }
                }

                Item {
                    id: trackWrap
                    Layout.fillWidth: true
                    Layout.preferredHeight: 14

                    Rectangle {
                        id: trackBg
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 8
                        radius: 4
                        color: Qt.rgba(1, 1, 1, 0.12)

                        Rectangle {
                            height: parent.height
                            radius: 4
                            width: cap.interactive
                                   ? Math.max(8, parent.width * ((cap.val - cap.minVal) / Math.max(1, cap.maxVal - cap.minVal)))
                                   : parent.width * 0.65
                            opacity: cap.interactive ? 1.0 : 0.35
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0.0; color: cap.fillStart }
                                GradientStop { position: 1.0; color: cap.fillEnd }
                            }
                        }
                    }

                    Rectangle {
                        visible: cap.interactive
                        width: 14; height: 14; radius: 7
                        anchors.verticalCenter: parent.verticalCenter
                        x: Math.max(0, Math.min(parent.width - width,
                            (parent.width - width) * ((cap.val - cap.minVal) / Math.max(1, cap.maxVal - cap.minVal))))
                        color: "#FFFFFF"
                        border.width: 1.5
                        border.color: "#D4AF37"
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: cap.interactive
                        cursorShape: cap.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
                        function updateFromX(mx) {
                            var ratio = Math.max(0, Math.min(1, mx / Math.max(1, width)))
                            var nv = Math.round(cap.minVal + ratio * (cap.maxVal - cap.minVal))
                            cap.val = nv
                            cap.changedVal(nv)
                        }
                        onPressed: (mouse) => updateFromX(mouse.x)
                        onPositionChanged: (mouse) => { if (pressed) updateFromX(mouse.x) }
                    }
                }
            }
        }
    }

    // Compact Panel Trigger (Glossy Vyom Control Icon + DND dot + Battery)
    compactRepresentation: MouseArea {
        Layout.minimumWidth: pill.implicitWidth + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        property bool wasExpanded: false
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 10
            color: parent.containsMouse || root.expanded ? Qt.rgba(0.91, 0.74, 0.43, 0.14) : "transparent"
            border.width: root.expanded ? 1 : 0
            border.color: Qt.rgba(0.91, 0.74, 0.43, 0.45)
        }

        RowLayout {
            id: pill
            anchors.centerIn: parent
            spacing: 6

            Item {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                Image {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("../icons/vyom-control.svg")
                    sourceSize.width: 48
                    sourceSize.height: 48
                    smooth: true
                }
                // Subtle gold indicator dot when Do Not Disturb is active
                Rectangle {
                    visible: root.dnd
                    width: 7; height: 7; radius: 3.5
                    anchors.right: parent.right
                    anchors.top: parent.top
                    color: "#B89EFF"
                    border.width: 1
                    border.color: "#0D0F18"
                }
            }
            PlasmaComponents.Label {
                visible: root.battery >= 0
                text: root.battery + "%"
                font.pixelSize: 12
                font.weight: Font.Medium
                color: "#EEF2FF"
            }
        }
    }

    // Full Obsidian & Gold Control Center Popup
    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: 9

        // 1. Header with Branding, Battery & Session Actions
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                source: Qt.resolvedUrl("../icons/vyom-control.svg")
                sourceSize.width: 44; sourceSize.height: 44
                smooth: true
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label {
                    text: "VYOM CONTROL CENTER"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 0.9
                    color: "#E8BC6C"
                }
                PlasmaComponents.Label {
                    text: "v" + root.osVersion + " · Obsidian Sentinel"
                    font.pixelSize: 9
                    color: "#9EA6C2"
                }
            }
            Rectangle {
                visible: root.battery >= 0
                Layout.preferredHeight: 24
                Layout.preferredWidth: batRow.implicitWidth + 14
                radius: 12
                color: Qt.rgba(0.61, 0.49, 1.0, 0.16)
                border.width: 1
                border.color: Qt.rgba(0.72, 0.62, 1.0, 0.45)
                RowLayout {
                    id: batRow
                    anchors.centerIn: parent
                    spacing: 4
                    PlasmaComponents.Label {
                        text: root.battery + "%"
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: "#D6C8FF"
                    }
                }
            }
            PlasmaComponents.ToolButton {
                icon.name: "system-lock-screen-symbolic"
                PlasmaComponents.ToolTip.visible: hovered
                PlasmaComponents.ToolTip.text: "Lock Screen"
                onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper lock") }
            }
            PlasmaComponents.ToolButton {
                icon.name: "system-shutdown-symbolic"
                PlasmaComponents.ToolTip.visible: hovered
                PlasmaComponents.ToolTip.text: "Power Menu"
                onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper logout") }
            }
        }

        // 2. 2x2 Quick Hardware & Mode Tiles
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            rowSpacing: 8
            columnSpacing: 8

            Tile {
                title: root.netName
                subtitle: root.wifi < 0 ? "Wired Ethernet" : (root.wifi === 1 ? "Wi-Fi Connected" : "Wi-Fi Off")
                iconName: root.wifi < 0 ? "network-wired-symbolic" : "network-wireless-symbolic"
                active: root.wifi === 1 || root.wifi < 0
                available: root.wifi >= 0
                accentColor: "#E8BC6C"
                onToggled: root.helper("toggle wifi")
            }
            Tile {
                title: "Bluetooth"
                subtitle: root.bt < 0 ? "No adapter" : (root.bt === 1 ? "Connected" : "Off")
                iconName: "preferences-system-bluetooth"
                active: root.bt === 1
                available: root.bt >= 0
                accentColor: "#9C7CFF"
                onToggled: root.helper("toggle bt")
            }
            Tile {
                title: "Night Light"
                subtitle: root.night ? "Warm Active" : "Off"
                iconName: "redshift-status-on"
                active: root.night
                accentColor: "#E8BC6C"
                onToggled: root.helper("toggle night")
            }
            Tile {
                title: "Power Mode"
                subtitle: root.powerLabel(root.powerProfile)
                iconName: "speedometer"
                active: root.powerProfile === "performance"
                accentColor: "#9C7CFF"
                onToggled: root.helper("toggle power")
            }
        }

        // 3. Sleek Capsule Sliders (Volume + Display Brightness)
        CapsuleSlider {
            visible: root.volume >= 0
            label: "AUDIO · " + root.sinkName
            iconName: root.volume === 0 ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic"
            val: Math.max(0, root.volume)
            minVal: 0; maxVal: 100
            interactive: true
            valueText: root.volume + "%"
            fillStart: "#C89B3C"; fillEnd: "#F4D37E"
            onChangedVal: (nv) => { root.volume = nv; root.pendingVol = nv; volDebounce.restart() }
            onIconClicked: root.helper("toggle mute")
        }

        CapsuleSlider {
            label: root.brightness >= 0 ? "DISPLAY BRIGHTNESS" : "DISPLAY BRIGHTNESS (VM HOST)"
            iconName: "brightness-high-symbolic"
            val: root.brightness >= 0 ? root.brightness : 75
            minVal: 5; maxVal: 100
            interactive: root.brightness >= 0
            valueText: root.brightness >= 0 ? root.brightness + "%" : "Auto"
            fillStart: "#7B5CE6"; fillEnd: "#C2ADFF"
            onChangedVal: (nv) => { root.brightness = nv; root.pendingBright = nv; brightDebounce.restart() }
        }

        // 4. Integrated Notifications Hub Card
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: notifCol.implicitHeight + 18
            radius: 13
            color: Qt.rgba(1, 1, 1, 0.045)
            border.width: 1
            border.color: root.dnd ? "#B89EFF" : Qt.rgba(0.83, 0.69, 0.22, 0.24)

            ColumnLayout {
                id: notifCol
                anchors.fill: parent
                anchors.margins: 10
                spacing: 7

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Kirigami.Icon {
                        source: root.dnd ? "notifications-disabled-symbolic" : "notifications-symbolic"
                        Layout.preferredWidth: 16
                        Layout.preferredHeight: 16
                        isMask: true
                        color: root.dnd ? "#B89EFF" : "#E8BC6C"
                    }
                    PlasmaComponents.Label {
                        text: "NOTIFICATIONS"
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        font.letterSpacing: 0.7
                        color: "#E8BC6C"
                    }
                    Item { Layout.fillWidth: true }
                    PlasmaComponents.Label {
                        text: root.notifStatus
                        font.pixelSize: 10
                        color: root.dnd ? "#B89EFF" : "#5EDA9A"
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    PlasmaComponents.Button {
                        Layout.fillWidth: true
                        text: root.dnd ? "Resume Alerts" : "Do Not Disturb"
                        icon.name: root.dnd ? "notifications-symbolic" : "notifications-disabled-symbolic"
                        onClicked: root.helper("toggle dnd")
                    }
                    PlasmaComponents.Button {
                        text: "Test"
                        onClicked: root.run("/usr/bin/vyom-cc-helper notifications-test")
                    }
                    PlasmaComponents.Button {
                        text: "Manage"
                        onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper notifications-open") }
                    }
                }
            }
        }

        // 5. Frosted Media Player Card
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            radius: 13
            color: Qt.rgba(1, 1, 1, 0.045)
            border.width: 1
            border.color: Qt.rgba(0.83, 0.69, 0.22, 0.20)

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 11
                anchors.rightMargin: 6
                spacing: 6
                Kirigami.Icon {
                    source: "media-album-track"
                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                    isMask: true
                    color: "#B89EFF"
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    PlasmaComponents.Label { Layout.fillWidth: true; text: root.mediaTitle; elide: Text.ElideRight; font.pixelSize: 12; font.weight: Font.Medium }
                    PlasmaComponents.Label { Layout.fillWidth: true; visible: text !== ""; text: root.mediaArtist; elide: Text.ElideRight; opacity: 0.7; font.pixelSize: 10 }
                }
                PlasmaComponents.ToolButton { icon.name: "media-skip-backward"; onClicked: root.helper("media previous") }
                PlasmaComponents.ToolButton { icon.name: root.mediaPlaying ? "media-playback-pause" : "media-playback-start"; onClicked: root.helper("media play-pause") }
                PlasmaComponents.ToolButton { icon.name: "media-skip-forward"; onClicked: root.helper("media next") }
            }
        }

        // 6. Phase 3 Ecosystem Strip (Android | WinCore | Self-Heal | Local AI)
        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Android"
                onClicked: { root.expanded = false; root.run("/usr/bin/vyom-droid-setup menu") }
            }
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Run .EXE"
                onClicked: { root.expanded = false; root.run("/usr/bin/vyom-exe-launch") }
            }
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Self-Heal"
                onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-doctor --heal") }
            }
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Vyom AI"
                onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-ai") }
            }
        }

        // 7. System & Atomic Safety Strip (Update | Health | Rollback | Settings)
        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Update"
                onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-update now") }
            }
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Health"
                onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-doctor") }
            }
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Rollback"
                onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper rollback") }
            }
            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Settings"
                onClicked: { root.expanded = false; root.run("systemsettings") }
            }
        }
    }
}
