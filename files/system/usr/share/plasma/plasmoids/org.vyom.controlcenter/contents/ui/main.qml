import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Vyom Status & Control Center"
    toolTipSubText: "Click Network, Volume, Notifications, Control Center, or Battery"

    // Dedicated popup view: "volume" | "network" | "battery" | "notifications" | "controls"
    readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    property string activeView: "controls"

    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: "Taskbar: Toggle Auto-Hide"; icon.name: "view-hidden"; onTriggered: root.run("/usr/bin/vyom-panel-ctrl bar-hide toggle") },
        PlasmaCore.Action { text: "Move Taskbar to Bottom";    icon.name: "go-down-symbolic"; onTriggered: root.run("/usr/bin/vyom-panel-ctrl bar-pos bottom") },
        PlasmaCore.Action { text: "Move Taskbar to Top";       icon.name: "go-up-symbolic"; onTriggered: root.run("/usr/bin/vyom-panel-ctrl bar-pos top") },
        PlasmaCore.Action { text: "Move Taskbar to Left";      icon.name: "go-previous-symbolic"; onTriggered: root.run("/usr/bin/vyom-panel-ctrl bar-pos left") },
        PlasmaCore.Action { text: "Move Taskbar to Right";     icon.name: "go-next-symbolic"; onTriggered: root.run("/usr/bin/vyom-panel-ctrl bar-pos right") },
        PlasmaCore.Action { text: "Open Vyom Customizer...";   icon.name: "vyom-customizer"; onTriggered: root.run("/usr/bin/vyom-customizer") }
    ]

    property int wifi: -1
    property string netName: "Wired"
    property string ethState: "Connected"
    property var wifiList: []
    property int bt: -1
    property bool night: false
    property bool dnd: false
    property string powerProfile: "balanced"
    property int volume: -1
    property bool muted: false
    property string sinkName: "Default Audio"
    property int brightness: -1
    property int battery: -1
    property string batState: ""
    property string batHealth: "100%"
    property string notifStatus: "Active"
    property string mediaTitle: "Nothing playing"
    property string mediaArtist: ""
    property bool mediaPlaying: false
    property string osVersion: "4.2"

    property int notifCount: notifLoader.item ? notifLoader.item.unreadCount : 0

    Loader {
        id: notifLoader
        source: Qt.resolvedUrl("NotificationsBridge.qml")
    }

    function openView(viewName) {
        root.run("/usr/bin/vyom-sound-event click")
        if (root.expanded && root.activeView === viewName) {
            root.expanded = false
        } else {
            root.activeView = viewName
            root.expanded = true
            root.poll()
            if (viewName === "network") root.run("/usr/bin/vyom-cc-helper wifi-list")
        }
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
                    else if (k === "ETH_STATE") root.ethState = v
                    else if (k === "BT") root.bt = Number(v)
                    else if (k === "NIGHT") root.night = v === "1"
                    else if (k === "DND") root.dnd = v === "1"
                    else if (k === "POWER") root.powerProfile = v
                    else if (k === "VOL") root.volume = Number(v)
                    else if (k === "MUTED") root.muted = v === "1"
                    else if (k === "SINK_NAME") root.sinkName = v
                    else if (k === "BRIGHT") root.brightness = Number(v)
                    else if (k === "BAT") root.battery = Number(v)
                    else if (k === "BAT_STATE") root.batState = v
                    else if (k === "BAT_HEALTH") root.batHealth = v
                    else if (k === "NOTIF_STATUS") root.notifStatus = v
                    else if (k === "TITLE") root.mediaTitle = v
                    else if (k === "ARTIST") root.mediaArtist = v
                    else if (k === "PLAYING") root.mediaPlaying = v === "1"
                    else if (k === "OS_VER") root.osVersion = v
                }
            } else if (source === "/usr/bin/vyom-cc-helper wifi-list") {
                var rows = (data["stdout"] || "").trim().split("\n")
                var arr = []
                for (var j = 0; j < rows.length; j++) {
                    var parts = rows[j].split("|")
                    if (parts.length >= 3 && parts[1].length > 0) {
                        arr.push({ active: parts[0] === "*", ssid: parts[1], signal: parts[2], sec: parts[3] || "" })
                    }
                }
                root.wifiList = arr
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
        Layout.preferredHeight: 54
        radius: 12
        opacity: available ? 1 : 0.50
        color: active ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.20)
                      : (tileHover.containsMouse && available ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.045))
        border.width: 1
        border.color: active ? accentColor : Qt.rgba(0.83, 0.69, 0.22, 0.22)

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8
            Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                radius: 14
                color: tile.active ? tile.accentColor : Qt.rgba(1, 1, 1, 0.08)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    source: tile.iconName
                    width: 15; height: 15
                    isMask: true
                    color: tile.active ? "#0D0F18" : "#EEF2FF"
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label {
                    Layout.fillWidth: true; text: tile.title; elide: Text.ElideRight
                    font.pixelSize: 11; font.weight: Font.DemiBold; color: "#EEF2FF"
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true; text: tile.subtitle; elide: Text.ElideRight
                    font.pixelSize: 9; color: tile.active ? tile.accentColor : "#9EA6C2"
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
        radius: 12
        color: Qt.rgba(1, 1, 1, 0.045)
        border.width: 1
        border.color: Qt.rgba(0.83, 0.69, 0.22, 0.22)

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 11; anchors.rightMargin: 11
            anchors.topMargin: 5; anchors.bottomMargin: 6
            spacing: 4

            RowLayout {
                Layout.fillWidth: true; spacing: 6
                PlasmaComponents.Label {
                    text: cap.label; font.pixelSize: 10; font.weight: Font.Bold
                    color: "#B4BCD6"; Layout.fillWidth: true; elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    text: cap.valueText; font.pixelSize: 10; font.weight: Font.Bold; color: "#E8BC6C"
                }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                MouseArea {
                    Layout.preferredWidth: 18; Layout.preferredHeight: 18
                    cursorShape: Qt.PointingHandCursor
                    onClicked: cap.iconClicked()
                    Kirigami.Icon { anchors.fill: parent; source: cap.iconName; isMask: true; color: "#E8BC6C" }
                }
                Item {
                    Layout.fillWidth: true; Layout.preferredHeight: 14
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width; height: 8; radius: 4
                        color: Qt.rgba(1, 1, 1, 0.12)
                        Rectangle {
                            height: parent.height; radius: 4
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
                        color: "#FFFFFF"; border.width: 1.5; border.color: "#D4AF37"
                    }
                    MouseArea {
                        anchors.fill: parent; enabled: cap.interactive
                        cursorShape: cap.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
                        function updateFromX(mx) {
                            var ratio = Math.max(0, Math.min(1, mx / Math.max(1, width)))
                            var nv = Math.round(cap.minVal + ratio * (cap.maxVal - cap.minVal))
                            cap.val = nv; cap.changedVal(nv)
                        }
                        onPressed: (mouse) => updateFromX(mouse.x)
                        onPositionChanged: (mouse) => { if (pressed) updateFromX(mouse.x) }
                    }
                }
            }
        }
    }

    // =========================================================================
    // COMPACT BOTTOM-RIGHT STATUS PILL — EACH ICON OPENS ITS OWN DEDICATED POPUP
    // =========================================================================
    compactRepresentation: Item {
        Layout.minimumWidth: root.isVertical ? 44 : (statusRow.implicitWidth + 18)
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: root.isVertical ? 60 : Layout.minimumWidth
        Layout.minimumHeight: root.isVertical ? (statusRow.implicitHeight + 16) : 34
        Layout.preferredHeight: Layout.minimumHeight

        GridLayout {
            id: statusRow
            anchors.centerIn: parent
            columns: root.isVertical ? 1 : 6
            columnSpacing: 6
            rowSpacing: 6

            // 1. Network Icon -> Opens Network-Only Popup
            MouseArea {
                Layout.preferredWidth: 26; Layout.preferredHeight: 28
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: root.openView("network")
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse || (root.expanded && root.activeView === "network")
                           ? Qt.rgba(0.91, 0.74, 0.43, 0.18) : "transparent"
                }
                Kirigami.Icon {
                    anchors.centerIn: parent; width: 20; height: 20
                    source: root.wifi === 1 ? "vyom-net-wifi" : (root.wifi === 0 ? "vyom-net-off" : "vyom-net-wired")
                }
            }

            // 2. Volume Icon -> Opens Volume-Only Popup (Slider + Mute Button)
            MouseArea {
                Layout.preferredWidth: 26; Layout.preferredHeight: 28
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: root.openView("volume")
                onWheel: (wheel) => {
                    if (root.volume >= 0) {
                        var delta = wheel.angleDelta.y > 0 ? 5 : -5
                        var nv = Math.max(0, Math.min(100, root.volume + delta))
                        root.volume = nv; root.pendingVol = nv; volDebounce.restart()
                    }
                }
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse || (root.expanded && root.activeView === "volume")
                           ? Qt.rgba(0.91, 0.74, 0.43, 0.18) : "transparent"
                }
                Kirigami.Icon {
                    anchors.centerIn: parent; width: 20; height: 20
                    source: (root.muted || root.volume === 0) ? "vyom-vol-mute" : "vyom-vol-high"
                }
            }

            // 3. Notifications Icon -> Opens Notifications-Only Popup
            MouseArea {
                Layout.preferredWidth: 28; Layout.preferredHeight: 28
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: root.openView("notifications")
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse || (root.expanded && root.activeView === "notifications")
                           ? Qt.rgba(0.91, 0.74, 0.43, 0.18) : "transparent"
                }
                Kirigami.Icon {
                    anchors.centerIn: parent; width: 20; height: 20
                    source: root.dnd ? "vyom-notify-dnd" : "vyom-notify"
                }
                Rectangle {
                    visible: root.notifCount > 0 && !root.dnd
                    width: 14; height: 14; radius: 7
                    anchors.right: parent.right; anchors.top: parent.top
                    color: "#9C7CFF"; border.width: 1; border.color: "#0D0F18"
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: root.notifCount > 9 ? "9+" : String(root.notifCount)
                        font.pixelSize: 8; font.weight: Font.Bold; color: "#FFFFFF"
                    }
                }
            }

            // 4. Control Center Icon -> Opens Portrait Control Center
            MouseArea {
                Layout.preferredWidth: 26; Layout.preferredHeight: 28
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: root.openView("controls")
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse || (root.expanded && root.activeView === "controls")
                           ? Qt.rgba(0.91, 0.74, 0.43, 0.18) : "transparent"
                }
                Kirigami.Icon {
                    anchors.centerIn: parent; width: 20; height: 20
                    source: "vyom-control"
                }
            }

            // 5. Battery Icon & % -> Opens Battery Health-Only Popup
            MouseArea {
                visible: root.battery >= 0
                Layout.preferredWidth: batInner.implicitWidth + 10
                Layout.preferredHeight: 28
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: root.openView("battery")
                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: parent.containsMouse || (root.expanded && root.activeView === "battery")
                           ? Qt.rgba(0.91, 0.74, 0.43, 0.18) : "transparent"
                }
                RowLayout {
                    id: batInner
                    anchors.centerIn: parent
                    spacing: 5
                    Kirigami.Icon {
                        Layout.preferredWidth: 20; Layout.preferredHeight: 20
                        source: root.batState === "Charging" ? "vyom-battery-charging" : "vyom-battery"
                    }
                    PlasmaComponents.Label {
                        text: root.battery + "%"
                        font.pixelSize: 11; font.weight: Font.DemiBold; color: "#EEF2FF"
                    }
                }
            }
        }
    }

    // =========================================================================
    // DEDICATED POPUPS CONTAINER (Dynamically sizes to the active icon!)
    // =========================================================================
    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: root.activeView === "volume" || root.activeView === "battery" ? 280
                           : (root.activeView === "network" ? 305 : 336)
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: 344
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: 9

        // ---------------------------------------------------------------------
        // VIEW 1: VOLUME-ONLY POPUP (Slider + Bottom Mute/Unmute Button)
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: root.activeView === "volume"
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Image {
                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                    source: Qt.resolvedUrl((root.muted || root.volume === 0) ? "../icons/vyom-vol-mute.svg" : "../icons/vyom-vol-high.svg")
                    sourceSize.width: 40; sourceSize.height: 40; smooth: true
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true; text: "VOLUME"; font.pixelSize: 12; font.weight: Font.Bold
                    font.letterSpacing: 0.9; color: "#E8BC6C"
                }
                PlasmaComponents.Label {
                    text: root.muted ? "Muted" : (root.volume + "%")
                    font.pixelSize: 12; font.weight: Font.Bold; color: root.muted ? "#E86A7D" : "#FFFFFF"
                }
            }

            CapsuleSlider {
                label: root.sinkName
                iconName: (root.muted || root.volume === 0) ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic"
                val: Math.max(0, root.volume)
                minVal: 0; maxVal: 100
                interactive: true
                valueText: root.muted ? "Muted" : (root.volume + "%")
                fillStart: "#C89B3C"; fillEnd: "#F4D37E"
                onChangedVal: (nv) => { root.volume = nv; root.pendingVol = nv; volDebounce.restart() }
                onIconClicked: root.helper("toggle mute")
            }

            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: (root.muted || root.volume === 0) ? "Unmute Audio" : "Mute Audio"
                icon.name: (root.muted || root.volume === 0) ? "audio-volume-high-symbolic" : "audio-volume-muted-symbolic"
                onClicked: root.helper("toggle mute")
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 2: NETWORK-ONLY POPUP (Ethernet Status + Available Wi-Fi)
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: root.activeView === "network"
            Layout.fillWidth: true
            spacing: 9

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Image {
                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                    source: Qt.resolvedUrl(root.wifi === 1 ? "../icons/vyom-net-wifi.svg" : "../icons/vyom-net-wired.svg")
                    sourceSize.width: 40; sourceSize.height: 40; smooth: true
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true; text: "NETWORK"; font.pixelSize: 12; font.weight: Font.Bold
                    font.letterSpacing: 0.9; color: "#E8BC6C"
                }
                PlasmaComponents.Button {
                    visible: root.wifi >= 0
                    text: root.wifi === 1 ? "Wi-Fi On" : "Wi-Fi Off"
                    onClicked: root.helper("toggle wifi")
                }
            }

            // Wired Ethernet Status Card
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 11
                color: Qt.rgba(1, 1, 1, 0.045); border.width: 1; border.color: Qt.rgba(0.83, 0.69, 0.22, 0.26)
                RowLayout {
                    anchors.fill: parent; anchors.margins: 10; spacing: 8
                    Kirigami.Icon { source: "network-wired-symbolic"; Layout.preferredWidth: 18; Layout.preferredHeight: 18; isMask: true; color: "#E8BC6C" }
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 0
                        PlasmaComponents.Label { text: "Ethernet Connection"; font.pixelSize: 11; font.weight: Font.DemiBold; color: "#FFFFFF" }
                        PlasmaComponents.Label { text: root.ethState; font.pixelSize: 10; color: "#5EDA9A" }
                    }
                }
            }

            // Wi-Fi Section
            PlasmaComponents.Label {
                text: root.wifi < 0 ? "WI-FI: No Wi-Fi adapter detected" : "AVAILABLE WI-FI NETWORKS"
                font.pixelSize: 10; font.weight: Font.Bold; color: "#9EA6C2"
            }

            ColumnLayout {
                visible: root.wifi === 1 && root.wifiList.length > 0
                Layout.fillWidth: true; spacing: 5
                Repeater {
                    model: root.wifiList
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 36; radius: 9
                        color: modelData.active ? Qt.rgba(0.83, 0.69, 0.22, 0.18) : Qt.rgba(1, 1, 1, 0.04)
                        border.width: 1; border.color: modelData.active ? "#E8BC6C" : Qt.rgba(1, 1, 1, 0.08)
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                            PlasmaComponents.Label { Layout.fillWidth: true; text: modelData.ssid; elide: Text.ElideRight; font.pixelSize: 11; color: "#FFFFFF" }
                            PlasmaComponents.Label { text: modelData.signal + "%"; font.pixelSize: 10; color: "#E8BC6C" }
                        }
                    }
                }
            }

            PlasmaComponents.Button {
                Layout.fillWidth: true
                text: "Network & Wi-Fi Settings"
                onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper net-settings") }
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 3: BATTERY HEALTH-ONLY POPUP
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: root.activeView === "battery"
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Image {
                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                    source: Qt.resolvedUrl(root.batState === "Charging" ? "../icons/vyom-battery-charging.svg" : "../icons/vyom-battery.svg")
                    sourceSize.width: 40; sourceSize.height: 40; smooth: true
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true; text: "BATTERY HEALTH"; font.pixelSize: 12; font.weight: Font.Bold
                    font.letterSpacing: 0.9; color: "#E8BC6C"
                }
                PlasmaComponents.Label {
                    text: root.battery + "%"
                    font.pixelSize: 14; font.weight: Font.Bold; color: "#FFFFFF"
                }
            }

            // Battery Charge Bar
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 10; radius: 5
                color: Qt.rgba(1, 1, 1, 0.12)
                Rectangle {
                    height: parent.height; radius: 5
                    width: parent.width * Math.max(0.05, Math.min(1, root.battery / 100.0))
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#C89B3C" }
                        GradientStop { position: 1.0; color: "#F4D37E" }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 74; radius: 12
                color: Qt.rgba(1, 1, 1, 0.045); border.width: 1; border.color: Qt.rgba(0.83, 0.69, 0.22, 0.22)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 10; spacing: 4
                    RowLayout {
                        Layout.fillWidth: true
                        PlasmaComponents.Label { Layout.fillWidth: true; text: "Status"; font.pixelSize: 11; color: "#9EA6C2" }
                        PlasmaComponents.Label { text: root.batState; font.pixelSize: 11; font.weight: Font.DemiBold; color: "#5EDA9A" }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        PlasmaComponents.Label { Layout.fillWidth: true; text: "Battery Health"; font.pixelSize: 11; color: "#9EA6C2" }
                        PlasmaComponents.Label { text: root.batHealth; font.pixelSize: 11; font.weight: Font.DemiBold; color: "#E8BC6C" }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        PlasmaComponents.Label { Layout.fillWidth: true; text: "Power Profile"; font.pixelSize: 11; color: "#9EA6C2" }
                        PlasmaComponents.Label { text: root.powerLabel(root.powerProfile); font.pixelSize: 11; font.weight: Font.DemiBold; color: "#D2C2FF" }
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 4: NOTIFICATIONS-ONLY POPUP
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: root.activeView === "notifications"
            Layout.fillWidth: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Image {
                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                    source: Qt.resolvedUrl(root.dnd ? "../icons/vyom-notify-dnd.svg" : "../icons/vyom-notify.svg")
                    sourceSize.width: 40; sourceSize.height: 40; smooth: true
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true; text: "NOTIFICATIONS"; font.pixelSize: 12; font.weight: Font.Bold
                    font.letterSpacing: 0.9; color: "#E8BC6C"
                }
                PlasmaComponents.Label {
                    text: root.notifStatus; font.pixelSize: 10; color: root.dnd ? "#B89EFF" : "#5EDA9A"
                }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: 6
                PlasmaComponents.Button {
                    Layout.fillWidth: true
                    text: root.dnd ? "Resume Alerts" : "Do Not Disturb"
                    onClicked: root.helper("toggle dnd")
                }
                PlasmaComponents.Button {
                    text: "Test"
                    onClicked: root.run("/usr/bin/vyom-cc-helper notifications-test")
                }
                PlasmaComponents.Button {
                    text: "Clear"
                    enabled: root.notifCount > 0
                    onClicked: if (notifLoader.item) notifLoader.item.clearAll()
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 250; radius: 12
                color: Qt.rgba(1, 1, 1, 0.035); border.width: 1
                border.color: root.dnd ? "#B89EFF" : Qt.rgba(0.83, 0.69, 0.22, 0.22)

                ColumnLayout {
                    anchors.centerIn: parent; visible: root.notifCount === 0; spacing: 6
                    Image {
                        Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 36; Layout.preferredHeight: 36
                        source: Qt.resolvedUrl(root.dnd ? "../icons/vyom-notify-dnd.svg" : "../icons/vyom-notify.svg")
                        sourceSize.width: 72; sourceSize.height: 72; smooth: true
                    }
                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.dnd ? "Do Not Disturb Enabled" : "No New Notifications"
                        font.pixelSize: 12; font.weight: Font.DemiBold; color: "#EEF2FF"
                    }
                }

                ListView {
                    id: notifList
                    anchors.fill: parent; anchors.margins: 8
                    visible: root.notifCount > 0; clip: true; spacing: 6
                    model: notifLoader.item ? notifLoader.item.notificationsModel : null
                    delegate: Rectangle {
                        width: notifList.width; height: cardCol.implicitHeight + 14; radius: 10
                        color: Qt.rgba(1, 1, 1, 0.055); border.width: 1; border.color: Qt.rgba(0.83, 0.69, 0.22, 0.24)
                        RowLayout {
                            anchors.fill: parent; anchors.margins: 7; spacing: 6
                            ColumnLayout {
                                id: cardCol; Layout.fillWidth: true; spacing: 2
                                PlasmaComponents.Label { Layout.fillWidth: true; text: (model.applicationName || "Vyom OS").toUpperCase(); font.pixelSize: 9; font.weight: Font.Bold; color: "#E8BC6C"; elide: Text.ElideRight }
                                PlasmaComponents.Label { Layout.fillWidth: true; text: model.summary || "Notification"; font.pixelSize: 11; font.weight: Font.DemiBold; color: "#FFFFFF"; wrapMode: Text.Wrap }
                                PlasmaComponents.Label { Layout.fillWidth: true; visible: text.length > 0; text: model.body || ""; font.pixelSize: 10; color: "#C4CCE4"; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight }
                            }
                            PlasmaComponents.ToolButton {
                                Layout.alignment: Qt.AlignTop; icon.name: "window-close-symbolic"
                                onClicked: if (notifLoader.item) notifLoader.item.dismissRow(index)
                            }
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 5: SLEEK PORTRAIT CONTROL CENTER (336px wide, taller 2-col grid)
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: root.activeView === "controls"
            Layout.fillWidth: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Image {
                    Layout.preferredWidth: 20; Layout.preferredHeight: 20
                    source: Qt.resolvedUrl("../icons/vyom-control.svg")
                    sourceSize.width: 40; sourceSize.height: 40; smooth: true
                }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 0
                    PlasmaComponents.Label { text: "VYOM CONTROL CENTER"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 0.8; color: "#E8BC6C" }
                    PlasmaComponents.Label { text: "v" + root.osVersion + " · Obsidian Suite"; font.pixelSize: 9; color: "#9EA6C2" }
                }
                PlasmaComponents.ToolButton {
                    icon.name: "system-lock-screen-symbolic"
                    onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper lock") }
                }
                PlasmaComponents.ToolButton {
                    icon.name: "system-shutdown-symbolic"
                    onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper logout") }
                }
            }

            GridLayout {
                Layout.fillWidth: true; columns: 2; rowSpacing: 7; columnSpacing: 7
                Tile {
                    title: root.netName; subtitle: root.wifi < 0 ? "Wired Link" : (root.wifi === 1 ? "Wi-Fi On" : "Wi-Fi Off")
                    iconName: root.wifi < 0 ? "network-wired-symbolic" : "network-wireless-symbolic"
                    active: root.wifi === 1 || root.wifi < 0; available: root.wifi >= 0; accentColor: "#E8BC6C"
                    onToggled: root.helper("toggle wifi")
                }
                Tile {
                    title: "Bluetooth"; subtitle: root.bt < 0 ? "No adapter" : (root.bt === 1 ? "Connected" : "Off")
                    iconName: "preferences-system-bluetooth"; active: root.bt === 1; available: root.bt >= 0; accentColor: "#9C7CFF"
                    onToggled: root.helper("toggle bt")
                }
                Tile {
                    title: "Night Light"; subtitle: root.night ? "Warm Active" : "Off"
                    iconName: "redshift-status-on"; active: root.night; accentColor: "#E8BC6C"
                    onToggled: root.helper("toggle night")
                }
                Tile {
                    title: "Power Mode"; subtitle: root.powerLabel(root.powerProfile)
                    iconName: "speedometer"; active: root.powerProfile === "performance"; accentColor: "#9C7CFF"
                    onToggled: root.helper("toggle power")
                }
            }

            // Display Brightness Control inside Control Center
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

            // Compact Media Strip
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 11
                color: Qt.rgba(1, 1, 1, 0.045); border.width: 1; border.color: Qt.rgba(0.83, 0.69, 0.22, 0.20)
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 4; spacing: 6
                    Kirigami.Icon { source: "media-album-track"; Layout.preferredWidth: 16; Layout.preferredHeight: 16; isMask: true; color: "#B89EFF" }
                    PlasmaComponents.Label { Layout.fillWidth: true; text: root.mediaTitle; elide: Text.ElideRight; font.pixelSize: 11; font.weight: Font.Medium }
                    PlasmaComponents.ToolButton { icon.name: "media-skip-backward"; onClicked: root.helper("media previous") }
                    PlasmaComponents.ToolButton { icon.name: root.mediaPlaying ? "media-playback-pause" : "media-playback-start"; onClicked: root.helper("media play-pause") }
                    PlasmaComponents.ToolButton { icon.name: "media-skip-forward"; onClicked: root.helper("media next") }
                }
            }

            // Clean Portrait 2-Column Action Grid (Narrower & Taller!)
            GridLayout {
                Layout.fillWidth: true; columns: 2; rowSpacing: 6; columnSpacing: 6
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Android Apps"; onClicked: { root.expanded = false; root.run("/usr/bin/vyom-droid-setup menu") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Run .EXE";     onClicked: { root.expanded = false; root.run("/usr/bin/vyom-exe-launch") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Self-Heal";    onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-doctor --heal") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Vyom AI";      onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-ai") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Update OS";    onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-update now") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Rollback OS";  onClicked: { root.expanded = false; root.run("/usr/bin/vyom-cc-helper rollback") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Health Check"; onClicked: { root.expanded = false; root.run("konsole --hold -e /usr/bin/vyom-doctor") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Customizer";   onClicked: { root.expanded = false; root.run("/usr/bin/vyom-customizer") } }
            }
        }
    }
}
