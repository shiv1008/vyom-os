import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Control Center"

    // -1 means the hardware is not there
    property int wifi: -1
    property string netName: "Wired"
    property int bt: -1
    property bool night: false
    property bool dnd: false
    property int volume: -1
    property int brightness: -1
    property int battery: -1
    property string mediaTitle: "Nothing playing"
    property string mediaArtist: ""
    property bool mediaPlaying: false

    function run(cmd) { exec.connectSource(cmd) }
    function poll() { run("/usr/bin/vyom-cc-helper poll") }
    function helper(args) { run("/usr/bin/vyom-cc-helper " + args); refresh.restart() }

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
                    else if (k === "VOL") root.volume = Number(v)
                    else if (k === "BRIGHT") root.brightness = Number(v)
                    else if (k === "BAT") root.battery = Number(v)
                    else if (k === "TITLE") root.mediaTitle = v
                    else if (k === "ARTIST") root.mediaArtist = v
                    else if (k === "PLAYING") root.mediaPlaying = v === "1"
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
    Timer { id: refresh; interval: 700; onTriggered: root.poll() }
    onExpandedChanged: if (expanded) poll()

    component Tile: Rectangle {
        id: tile
        property string title
        property string subtitle
        property string iconName
        property bool active: false
        property bool available: true
        signal toggled()

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 60
        radius: 12
        opacity: available ? 1 : 0.5
        color: active ? Qt.rgba(0.91, 0.74, 0.43, 0.20) : Qt.rgba(1, 1, 1, 0.06)
        border.width: 1
        border.color: active ? "#E8BC6C" : Qt.rgba(1, 1, 1, 0.10)

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8
            Kirigami.Icon {
                source: tile.iconName
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label { Layout.fillWidth: true; text: tile.title; elide: Text.ElideRight; font.pixelSize: 12 }
                PlasmaComponents.Label { Layout.fillWidth: true; text: tile.subtitle; elide: Text.ElideRight; font.pixelSize: 10; opacity: 0.7 }
            }
        }
        MouseArea {
            anchors.fill: parent
            enabled: tile.available
            onClicked: tile.toggled()
        }
    }

    compactRepresentation: MouseArea {
        // Plasma sizes panel items from Layout.*, not implicitWidth.
        // Without these three lines the icons overlap the tray and clock.
        Layout.minimumWidth: pill.implicitWidth + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        property bool wasExpanded: false
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded

        RowLayout {
            id: pill
            anchors.centerIn: parent
            spacing: 6
            Kirigami.Icon { source: "vyom-control"; Layout.preferredWidth: 22; Layout.preferredHeight: 22 }
            PlasmaComponents.Label { visible: root.battery >= 0; text: root.battery + "%" }
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        // Height follows the content, so nothing overflows or overlaps
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            PlasmaComponents.Label { text: "CONTROL CENTER"; font.weight: Font.Bold; color: "#E8BC6C" }
            Item { Layout.fillWidth: true }
            PlasmaComponents.Label { visible: root.battery >= 0; text: root.battery + "%" }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            rowSpacing: 8
            columnSpacing: 8

            Tile {
                title: root.netName
                subtitle: root.wifi < 0 ? "No Wi-Fi hardware" : "Wi-Fi"
                iconName: root.wifi < 0 ? "network-wired-symbolic" : "network-wireless-symbolic"
                active: root.wifi === 1
                available: root.wifi >= 0
                onToggled: root.helper("toggle wifi")
            }
            Tile {
                title: "Bluetooth"
                subtitle: root.bt < 0 ? "No adapter" : (root.bt === 1 ? "On" : "Off")
                iconName: "preferences-system-bluetooth"
                active: root.bt === 1
                available: root.bt >= 0
                onToggled: root.helper("toggle bt")
            }
            Tile {
                title: "Night Light"
                subtitle: root.night ? "On" : "Off"
                iconName: "redshift-status-on"
                active: root.night
                onToggled: root.helper("toggle night")
            }
            Tile {
                title: "Do Not Disturb"
                subtitle: root.dnd ? "On" : "Off"
                iconName: "notifications-disabled-symbolic"
                active: root.dnd
                onToggled: root.helper("toggle dnd")
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.volume >= 0
            Kirigami.Icon { source: "audio-volume-high-symbolic"; Layout.preferredWidth: 18; Layout.preferredHeight: 18 }
            PlasmaComponents.Slider {
                Layout.fillWidth: true
                from: 0; to: 100; stepSize: 5
                value: root.volume
                onMoved: { root.volume = Math.round(value); root.run("/usr/bin/vyom-cc-helper volume " + root.volume) }
            }
            PlasmaComponents.Label { text: root.volume + "%"; Layout.preferredWidth: 40 }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.brightness >= 0
            Kirigami.Icon { source: "brightness-high-symbolic"; Layout.preferredWidth: 18; Layout.preferredHeight: 18 }
            PlasmaComponents.Slider {
                Layout.fillWidth: true
                from: 5; to: 100; stepSize: 5
                value: root.brightness
                onMoved: { root.brightness = Math.round(value); root.run("/usr/bin/vyom-cc-helper brightness " + root.brightness) }
            }
            PlasmaComponents.Label { text: root.brightness + "%"; Layout.preferredWidth: 40 }
        }

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label { Layout.fillWidth: true; text: root.mediaTitle; elide: Text.ElideRight }
                PlasmaComponents.Label { Layout.fillWidth: true; visible: text !== ""; text: root.mediaArtist; elide: Text.ElideRight; opacity: 0.7; font.pixelSize: 10 }
            }
            PlasmaComponents.ToolButton { icon.name: "media-skip-backward"; onClicked: root.helper("media previous") }
            PlasmaComponents.ToolButton { icon.name: root.mediaPlaying ? "media-playback-pause" : "media-playback-start"; onClicked: root.helper("media play-pause") }
            PlasmaComponents.ToolButton { icon.name: "media-skip-forward"; onClicked: root.helper("media next") }
        }

        RowLayout {
            Layout.fillWidth: true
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
                text: "Settings"
                onClicked: { root.expanded = false; root.run("systemsettings") }
            }
        }
    }
}
