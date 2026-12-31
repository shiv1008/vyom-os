import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: hudRoot
    preferredRepresentation: fullRepresentation

    property string cpuText: "0%"
    property string ramText: "0.0 / 0.0 GB"
    property string netText: "0 KB/s"
    property string audioText: "48 kHz"

    Plasma5Support.DataSource {
        id: hudExec
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            var out = (data["stdout"] || "").trim()
            if (out.length > 0) {
                var parts = out.split("|")
                if (parts.length >= 4) {
                    hudRoot.cpuText = parts[0]
                    hudRoot.ramText = parts[1]
                    hudRoot.netText = parts[2]
                    hudRoot.audioText = parts[3]
                }
            }
            disconnectSource(sourceName)
        }
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: hudExec.connectSource("/usr/bin/vyom-hud-stats")
    }

    fullRepresentation: Item {
        Layout.preferredWidth: hudRow.implicitWidth + 32
        Layout.minimumWidth: hudRow.implicitWidth + 24
        Layout.preferredHeight: 36

        Rectangle {
            anchors.centerIn: parent
            width: hudRow.implicitWidth + 26
            height: 32
            radius: 16
            color: Qt.rgba(0.07, 0.08, 0.14, 0.78)
            border.width: 1
            border.color: Qt.rgba(0.91, 0.74, 0.43, 0.36)

            RowLayout {
                id: hudRow
                anchors.centerIn: parent
                spacing: 16

                RowLayout {
                    spacing: 5
                    PlasmaComponents.Label { text: "VYOM"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.2; color: "#E8BC6C" }
                    PlasmaComponents.Label { text: "v1.3"; font.pixelSize: 10; color: "#9C7CFF" }
                }

                Rectangle { width: 1; height: 14; color: Qt.rgba(1, 1, 1, 0.14) }

                RowLayout {
                    spacing: 5
                    PlasmaComponents.Label { text: "CPU"; font.pixelSize: 10; font.weight: Font.DemiBold; color: "#9BA2BE" }
                    PlasmaComponents.Label { text: hudRoot.cpuText; font.pixelSize: 11; font.weight: Font.Medium; color: "#F2E9D6" }
                }

                Rectangle { width: 1; height: 14; color: Qt.rgba(1, 1, 1, 0.14) }

                RowLayout {
                    spacing: 5
                    PlasmaComponents.Label { text: "RAM"; font.pixelSize: 10; font.weight: Font.DemiBold; color: "#9BA2BE" }
                    PlasmaComponents.Label { text: hudRoot.ramText; font.pixelSize: 11; font.weight: Font.Medium; color: "#F2E9D6" }
                }

                Rectangle { width: 1; height: 14; color: Qt.rgba(1, 1, 1, 0.14) }

                RowLayout {
                    spacing: 5
                    PlasmaComponents.Label { text: "NET"; font.pixelSize: 10; font.weight: Font.DemiBold; color: "#9BA2BE" }
                    PlasmaComponents.Label { text: hudRoot.netText; font.pixelSize: 11; font.weight: Font.Medium; color: "#B89EFF" }
                }

                Rectangle { width: 1; height: 14; color: Qt.rgba(1, 1, 1, 0.14) }

                RowLayout {
                    spacing: 5
                    PlasmaComponents.Label { text: "AUDIO"; font.pixelSize: 10; font.weight: Font.DemiBold; color: "#9BA2BE" }
                    PlasmaComponents.Label { text: hudRoot.audioText; font.pixelSize: 11; font.weight: Font.Medium; color: "#E8BC6C" }
                }
            }
        }
    }
}
