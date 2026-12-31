import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: hud
    preferredRepresentation: fullRepresentation

    property int cpu: 0
    property real ramUsed: 0
    property real ramTotal: 0
    property real down: 0
    property real up: 0
    property int volume: -1

    function rate(b) {
        return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " KB/s"
    }

    Plasma5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            var p = (data["stdout"] || "").trim().split("|")
            if (p.length === 6) {
                hud.cpu = Number(p[0])
                hud.ramUsed = Number(p[1])
                hud.ramTotal = Number(p[2])
                hud.down = Number(p[3])
                hud.up = Number(p[4])
                hud.volume = Number(p[5])
            }
            disconnectSource(source)
        }
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: exec.connectSource("/usr/bin/vyom-hud-stats")
    }

    // One telemetry column. Fixed width stops the panel jumping as numbers change.
    component Cell: ColumnLayout {
        id: cell
        property string label
        property string value
        property real fill: -1
        property int cellWidth: 100
        Layout.preferredWidth: cellWidth
        Layout.minimumWidth: cellWidth
        Layout.maximumWidth: cellWidth
        spacing: 1

        PlasmaComponents.Label {
            text: cell.label
            font.pixelSize: 10
            font.weight: Font.Bold
            color: "#E8BC6C"
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: cell.value
            font.pixelSize: 12
            elide: Text.ElideRight
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 3
            radius: 2
            opacity: cell.fill < 0 ? 0 : 1
            color: Qt.rgba(1, 1, 1, 0.14)
            Rectangle {
                height: parent.height
                radius: 2
                width: parent.width * Math.max(0, Math.min(1, cell.fill))
                color: "#9C7CFF"
            }
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: row.implicitWidth + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 18

            PlasmaComponents.Label {
                text: "VYOM OS // HUD"
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1
                color: "#B89EFF"
            }
            Cell { label: "CPU"; value: hud.cpu + "%"; fill: hud.cpu / 100; cellWidth: 70 }
            Cell {
                label: "RAM"
                value: hud.ramUsed.toFixed(1) + " / " + hud.ramTotal.toFixed(1) + " GB"
                fill: hud.ramTotal > 0 ? hud.ramUsed / hud.ramTotal : 0
                cellWidth: 105
            }
            Cell { label: "NET"; value: "↓ " + hud.rate(hud.down) + "  ↑ " + hud.rate(hud.up); cellWidth: 160 }
            Cell {
                label: "AUDIO"
                value: hud.volume < 0 ? "No device" : hud.volume + "%"
                fill: hud.volume < 0 ? -1 : hud.volume / 100
                cellWidth: 70
            }
        }
    }
}
