import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Vyom Control Center & Notifications"
    toolTipSubText: root.dnd ? "Do Not Disturb active" : (root.notifCount > 0 ? root.notifCount + " active notifications" : "All systems unified")

    property string activeTab: "controls" // "controls" | "notifications"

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
    property string osVersion: "2.6"

    // Safe live notifications bridge
    property int notifCount: notifLoader.item ? notifLoader.item.unreadCount : 0

    Loader {
        id: notifLoader
        source: Qt.resolvedUrl("NotificationsBridge.qml")
    }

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
        interval: root.expanded ? 2000 : 10000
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

    // Sculpted Quick Toggle Tile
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
        Layout.preferredHeight: 56
        radius: 13
        opacity: available ? 1 : 0.50
        color: active ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.20)
                      : (tileHover.containsMouse && available ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.045))
        border.width: 1
        border.color: active ? accentColor : Qt.rgba(0.83, 0.69, 0.22, 0.22)

        RowLayout {
            anchors.fill: parent
            anchors.margins: 9
            spacing: 9
            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 15
                color: tile.active ? tile.accentColor : Qt.rgba(1, 1, 1, 0.08)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    source: tile.iconName
                    width: 16; height: 16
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

    // Smooth Tick-Free Obsidian & Gold Capsule Slider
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
                    Layout.fillWidth: true
                    Layout.preferredHeight: 14

                    Rectangle {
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

    // =========================================================================
    // COMPACT BOTTOM-RIGHT STATUS PILL
    // 4 small (20px) unified glossy Obsidian & Gold icons + sleek Battery %
    // Zero stock white KDE icons, zero giant empty system-tray drawer!
    // =========================================================================
    compactRepresentation: Item {
        Layout.minimumWidth: statusRow.implicitWidth + 20
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth

        RowLayout {
            id: statusRow
            anchors.centerIn: parent
            spacing: 8

            // 1. Glossy Network Status Icon (20px)
            MouseArea {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 28
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.expanded && root.activeTab === "controls") root.expanded = false
                    else { root.activeTab = "controls"; root.expanded = true }
                }
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse ? Qt.rgba(0.91, 0.74, 0.43, 0.16) : "transparent"
                }
                Image {
                    anchors.centerIn: parent
                    width: 20; height: 20
                    source: Qt.resolvedUrl(root.wifi === 1 ? "../icons/vyom-net-wifi.svg"
                                         : (root.wifi === 0 ? "../icons/vyom-net-off.svg" : "../icons/vyom-net-wired.svg"))
                    sourceSize.width: 40; sourceSize.height: 40
                    smooth: true
                }
            }

            // 2. Glossy Volume Icon (20px; scroll wheel adjusts volume!)
            MouseArea {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 28
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.expanded && root.activeTab === "controls") root.expanded = false
                    else { root.activeTab = "controls"; root.expanded = true }
                }
                onWheel: (wheel) => {
                    if (root.volume >= 0) {
                        var delta = wheel.angleDelta.y > 0 ? 5 : -5
                        var nv = Math.max(0, Math.min(100, root.volume + delta))
                        root.volume = nv
                        root.pendingVol = nv
                        volDebounce.restart()
                    }
                }
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse ? Qt.rgba(0.91, 0.74, 0.43, 0.16) : "transparent"
                }
                Image {
                    anchors.centerIn: parent
                    width: 20; height: 20
                    source: Qt.resolvedUrl(root.volume === 0 ? "../icons/vyom-vol-mute.svg" : "../icons/vyom-vol-high.svg")
                    sourceSize.width: 40; sourceSize.height: 40
                    smooth: true
                }
            }

            // 3. Glossy Notifications Bell Icon (20px + glowing badge -> opens Notifications tab)
            MouseArea {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.expanded && root.activeTab === "notifications") root.expanded = false
                    else { root.activeTab = "notifications"; root.expanded = true }
                }
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse || (root.expanded && root.activeTab === "notifications")
                           ? Qt.rgba(0.91, 0.74, 0.43, 0.18) : "transparent"
                }
                Image {
                    anchors.centerIn: parent
                    width: 20; height: 20
                    source: Qt.resolvedUrl(root.dnd ? "../icons/vyom-notify-dnd.svg" : "../icons/vyom-notify.svg")
                    sourceSize.width: 40; sourceSize.height: 40
                    smooth: true
                }
                Rectangle {
                    visible: root.notifCount > 0 && !root.dnd
                    width: 14; height: 14; radius: 7
                    anchors.right: parent.right
                    anchors.top: parent.top
                    color: "#9C7CFF"
                    border.width: 1
                    border.color: "#0D0F18"
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: root.notifCount > 9 ? "9+" : String(root.notifCount)
                        font.pixelSize: 8
                        font.weight: Font.Bold
                        color: "#FFFFFF"
                    }
                }
            }

            // 4. Glossy Control Center + Compact Battery Gauge
            MouseArea {
                Layout.preferredWidth: ccInner.implicitWidth + 10
                Layout.preferredHeight: 28
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.expanded && root.activeTab === "controls") root.expanded = false
                    else { root.activeTab = "controls"; root.expanded = true }
                }
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse || (root.expanded && root.activeTab === "controls")
                           ? Qt.rgba(0.91, 0.74, 0.43, 0.18) : "transparent"
                }
                RowLayout {
                    id: ccInner
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        source: Qt.resolvedUrl("../icons/vyom-control.svg")
                        sourceSize.width: 40; sourceSize.height: 40
                        smooth: true
                    }
                    Image {
                        visible: root.battery >= 0
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        source: Qt.resolvedUrl(root.batState === "Charging" ? "../icons/vyom-battery-charging.svg" : "../icons/vyom-battery.svg")
                        sourceSize.width: 40; sourceSize.height: 40
                        smooth: true
                    }
                    PlasmaComponents.Label {
                        visible: root.battery >= 0
                        text: root.battery + "%"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: "#EEF2FF"
                    }
                }
            }
        }
    }

    // =========================================================================
    // FULL UNIFIED CONTROL CENTER + LIVE NOTIFICATIONS HUB POPUP
    // =========================================================================
    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: 380
        Layout.preferredWidth: 380
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: 9

        // 1. Header with Branding, Battery & Session Actions
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                Layout.preferredWidth: 22; Layout.preferredHeight: 22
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
                    text: "v" + root.osVersion + " · Obsidian Unity"
                    font.pixelSize: 9
                    color: "#9EA6C2"
                }
            }
            Rectangle {
                visible: root.battery >= 0
                Layout.preferredHeight: 24
                Layout.preferredWidth: batTxt.implicitWidth + 14
                radius: 12
                color: Qt.rgba(0.61, 0.49, 1.0, 0.16)
                border.width: 1
                border.color: Qt.rgba(0.72, 0.62, 1.0, 0.45)
                PlasmaComponents.Label {
                    id: batTxt
                    anchors.centerIn: parent
                    text: root.battery + "%"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: "#D6C8FF"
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

        // 2. Unified Segmented Pill Switcher: Controls  |  Notifications (N)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            radius: 11
            color: Qt.rgba(1, 1, 1, 0.045)
            border.width: 1
            border.color: Qt.rgba(0.83, 0.69, 0.22, 0.22)

            RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 4

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: root.activeTab === "controls" ? "#D4AF37" : "transparent"
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: "Controls"
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: root.activeTab === "controls" ? "#0D0F18" : "#CFD6EE"
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = "controls"
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: root.activeTab === "notifications" ? "#D4AF37" : "transparent"
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: root.notifCount > 0 ? ("Notifications (" + root.notifCount + ")") : "Notifications"
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: root.activeTab === "notifications" ? "#0D0F18" : "#CFD6EE"
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = "notifications"
                    }
                }
            }
        }

        // =====================================================================
        // TAB A: HARDWARE, MEDIA & ECOSYSTEM CONTROLS
        // =====================================================================
        ColumnLayout {
            visible: root.activeTab === "controls"
            Layout.fillWidth: true
            spacing: 8

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                Tile {
                    title: root.netName
                    subtitle: root.wifi < 0 ? "Wired Link" : (root.wifi === 1 ? "Wi-Fi Connected" : "Wi-Fi Off")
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

            // Frosted Media Player Card
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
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
                        Layout.preferredWidth: 18; Layout.preferredHeight: 18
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

            // Phase 3 Ecosystem Strip
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Android";   onClicked: { root.expanded = false; root.run("/usr/bin/vyom-droid-setup menu") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Run .EXE";  onClicked: { root.expanded = false; root.run("/usr/bin/vyom-exe-launch") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Self-Heal"; onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-doctor --heal") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Vyom AI";   onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-ai") } }
            }

            // System & Atomic Safety Strip
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Update";   onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-update now") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Health";   onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-doctor") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Rollback"; onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper rollback") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Settings"; onClicked: { root.expanded = false; root.run("systemsettings") } }
            }
        }

        // =====================================================================
        // TAB B: LIVE INTEGRATED NOTIFICATIONS FEED
        // =====================================================================
        ColumnLayout {
            visible: root.activeTab === "notifications"
            Layout.fillWidth: true
            spacing: 8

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
                    text: "Clear All"
                    enabled: root.notifCount > 0
                    onClicked: if (notifLoader.item) notifLoader.item.clearAll()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 270
                radius: 13
                color: Qt.rgba(1, 1, 1, 0.035)
                border.width: 1
                border.color: root.dnd ? "#B89EFF" : Qt.rgba(0.83, 0.69, 0.22, 0.22)

                // Empty State
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: root.notifCount === 0
                    spacing: 8
                    Image {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 40; Layout.preferredHeight: 40
                        source: Qt.resolvedUrl(root.dnd ? "../icons/vyom-notify-dnd.svg" : "../icons/vyom-notify.svg")
                        sourceSize.width: 80; sourceSize.height: 80
                        smooth: true
                    }
                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.dnd ? "Do Not Disturb Enabled" : "No New Notifications"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: "#EEF2FF"
                    }
                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.dnd ? "Incoming alerts are silenced cleanly." : "You're all caught up on Vyom OS."
                        font.pixelSize: 10
                        color: "#9EA6C2"
                    }
                }

                // Live Notification Cards List
                ListView {
                    id: notifList
                    anchors.fill: parent
                    anchors.margins: 8
                    visible: root.notifCount > 0
                    clip: true
                    spacing: 7
                    model: notifLoader.item ? notifLoader.item.notificationsModel : null

                    delegate: Rectangle {
                        width: notifList.width
                        height: cardCol.implicitHeight + 16
                        radius: 11
                        color: Qt.rgba(1, 1, 1, 0.055)
                        border.width: 1
                        border.color: Qt.rgba(0.83, 0.69, 0.22, 0.24)

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            ColumnLayout {
                                id: cardCol
                                Layout.fillWidth: true
                                spacing: 2
                                PlasmaComponents.Label {
                                    Layout.fillWidth: true
                                    text: (model.applicationName || "Vyom OS").toUpperCase()
                                    font.pixelSize: 9
                                    font.weight: Font.Bold
                                    color: "#E8BC6C"
                                    elide: Text.ElideRight
                                }
                                PlasmaComponents.Label {
                                    Layout.fillWidth: true
                                    text: model.summary || "Notification"
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: "#FFFFFF"
                                    wrapMode: Text.Wrap
                                }
                                PlasmaComponents.Label {
                                    Layout.fillWidth: true
                                    visible: text.length > 0
                                    text: model.body || ""
                                    font.pixelSize: 10
                                    color: "#C4CCE4"
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                }
                            }

                            PlasmaComponents.ToolButton {
                                Layout.alignment: Qt.AlignTop
                                icon.name: "window-close-symbolic"
                                onClicked: if (notifLoader.item) notifLoader.item.dismissRow(index)
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: "Status: " + root.notifStatus
                    font.pixelSize: 10
                    color: root.dnd ? "#B89EFF" : "#5EDA9A"
                }
                PlasmaComponents.Button {
                    text: "Notification Settings"
                    onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper notifications-open") }
                }
            }
        }
    }
}
