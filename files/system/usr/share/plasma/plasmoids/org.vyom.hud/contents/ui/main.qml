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

    component Cell: ColumnLayout {
        id: cell
        property string label
        property string value
        property real fill: -1
        property color barColor: "#E8BC6C"
        property int cellWidth: 96
        Layout.preferredWidth: cellWidth
        Layout.minimumWidth: cellWidth
        Layout.maximumWidth: cellWidth
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            PlasmaComponents.Label {
                text: cell.label
                font.pixelSize: 10
                font.weight: Font.Bold
                color: "#E8BC6C"
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: cell.value
                font.pixelSize: 11
                color: "#EEF2FF"
                elide: Text.ElideRight
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 3
            radius: 2
            opacity: cell.fill < 0 ? 0 : 1
            color: Qt.rgba(1, 1, 1, 0.12)
            Rectangle {
                height: parent.height
                radius: 2
                width: parent.width * Math.max(0, Math.min(1, cell.fill))
                color: cell.barColor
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
            spacing: 16

            PlasmaComponents.Label {
                text: "VYOM OS // HUD"
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1
                color: "#E8BC6C"
            }
            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 20
                color: Qt.rgba(0.83, 0.69, 0.22, 0.35)
            }
            Cell { label: "CPU"; value: hud.cpu + "%"; fill: hud.cpu / 100; barColor: "#E8BC6C"; cellWidth: 74 }
            Cell {
                label: "RAM"
                value: hud.ramUsed.toFixed(1) + "/" + hud.ramTotal.toFixed(1) + "G"
                fill: hud.ramTotal > 0 ? hud.ramUsed / hud.ramTotal : 0
                barColor: "#9C7CFF"
                cellWidth: 118
            }
            Cell { label: "NET"; value: "↓" + hud.rate(hud.down) + " ↑" + hud.rate(hud.up); cellWidth: 158 }
            Cell {
                label: "VOL"
                value: hud.volume < 0 ? "—" : hud.volume + "%"
                fill: hud.volume < 0 ? -1 : hud.volume / 100
                barColor: "#E8BC6C"
                cellWidth: 72
            }
        }
    }
}
