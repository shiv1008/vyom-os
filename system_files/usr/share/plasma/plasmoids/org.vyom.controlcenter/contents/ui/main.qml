import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    property string currentMarg: "kailash"
    property bool darkMode: true
    property bool focusMode: false
    property int glassOpacity: 70
    property int volumeLevel: 70

    switchWidth: Kirigami.Units.gridUnit * 16
    switchHeight: Kirigami.Units.gridUnit * 21

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
        function exec(cmd) {
            connectSource(cmd)
        }
    }

    compactRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.iconSizes.medium
        Layout.minimumHeight: Kirigami.Units.iconSizes.medium

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Kirigami.Units.iconSizes.smallMedium
            height: width
            source: "configure"
            color: root.expanded ? "#E5A95C" : Kirigami.Theme.textColor
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: Rectangle {
        Layout.preferredWidth: 336
        Layout.preferredHeight: 416
        Layout.minimumWidth: 316
        Layout.minimumHeight: 396
        radius: 18
        color: darkMode ? "#E614171E" : "#EBFAFBFD"
        border.width: 1
        border.color: darkMode ? "#33E5A95C" : "#33C27E2A"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 14

            // Header
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Vyom Control Center"
                    color: darkMode ? "#F3F4F6" : "#181C24"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }
                Text {
                    text: "v2.0"
                    color: "#E5A95C"
                    font.pixelSize: 11
                    font.weight: Font.Medium
                }
            }

            // 2x2 Quick Toggle Grid
            GridLayout {
                columns: 2
                columnSpacing: 10
                rowSpacing: 10
                Layout.fillWidth: true

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: 12
                    color: darkMode ? "#E5A95C" : "#22181C24"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8
                        Text { text: darkMode ? "◐" : "☀"; color: darkMode ? "#121418" : "#181C24"; font.pixelSize: 15 }
                        Text {
                            text: darkMode ? "Obsidian Dark" : "Daylight"
                            color: darkMode ? "#121418" : "#181C24"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            Layout.fillWidth: true
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            darkMode = !darkMode
                            executable.exec("vyom-marg theme " + (darkMode ? "dark" : "light"))
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: 12
                    color: focusMode ? "#E5A95C" : (darkMode ? "#262B36" : "#E5E9F0")

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8
                        Text { text: "☾"; color: focusMode ? "#121418" : (darkMode ? "#E5E7EB" : "#181C24"); font.pixelSize: 14 }
                        Text {
                            text: focusMode ? "Focus On" : "Focus"
                            color: focusMode ? "#121418" : (darkMode ? "#E5E7EB" : "#181C24")
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            Layout.fillWidth: true
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            focusMode = !focusMode
                            executable.exec("vyom-marg focus " + (focusMode ? "on" : "off"))
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: 12
                    color: darkMode ? "#262B36" : "#E5E9F0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8
                        Text { text: "◌"; color: "#E5A95C"; font.pixelSize: 14 }
                        Text {
                            text: "Network"
                            color: darkMode ? "#E5E7EB" : "#181C24"
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: executable.exec("systemsettings kcm_networkmanagement")
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: 12
                    color: darkMode ? "#262B36" : "#E5E9F0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8
                        Text { text: "ᛒ"; color: "#E5A95C"; font.pixelSize: 14 }
                        Text {
                            text: "Bluetooth"
                            color: darkMode ? "#E5E7EB" : "#181C24"
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: executable.exec("systemsettings kcm_bluetooth")
                    }
                }
            }

            // Sliders (Volume & Glass Blur)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Volume"; color: darkMode ? "#CBD5E1" : "#334155"; font.pixelSize: 12; Layout.preferredWidth: 78 }
                    QQC2.Slider {
                        Layout.fillWidth: true
                        from: 0; to: 100; value: volumeLevel; stepSize: 5
                        onMoved: {
                            volumeLevel = Math.round(value)
                            executable.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + (volumeLevel / 100.0).toFixed(2))
                        }
                    }
                    Text { text: volumeLevel + "%"; color: "#E5A95C"; font.pixelSize: 11; Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Glass Blur"; color: darkMode ? "#CBD5E1" : "#334155"; font.pixelSize: 12; Layout.preferredWidth: 78 }
                    QQC2.Slider {
                        Layout.fillWidth: true
                        from: 20; to: 100; value: glassOpacity; stepSize: 5
                        onMoved: {
                            glassOpacity = Math.round(value)
                            executable.exec("vyom-marg opacity " + glassOpacity)
                        }
                    }
                    Text { text: glassOpacity + "%"; color: "#E5A95C"; font.pixelSize: 11; Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight }
                }
            }

            // Labeled Vyom Marg 3-Mode Switcher
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: "Vyom Marg (Desktop Mode)"
                    color: darkMode ? "#CBD5E1" : "#334155"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 38
                    radius: 10
                    color: darkMode ? "#1E222C" : "#E2E8F0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 3
                        spacing: 4

                        Repeater {
                            model: [
                                { id: "kailash", label: "Kailash" },
                                { id: "tapas",   label: "Tapas" },
                                { id: "dhyan",   label: "Dhyan" }
                            ]

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 8
                                color: currentMarg === modelData.id ? "#E5A95C" : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: currentMarg === modelData.id ? "#121418" : (darkMode ? "#CBD5E1" : "#334155")
                                    font.pixelSize: 12
                                    font.weight: currentMarg === modelData.id ? Font.DemiBold : Font.Normal
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        currentMarg = modelData.id
                                        executable.exec("vyom-marg mode " + modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Footer: One-Click Check for Updates + All Settings
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 38
                    radius: 10
                    color: updMouse.containsMouse ? "#E5A95C" : (darkMode ? "#262B36" : "#E5E9F0")
                    border.width: 1
                    border.color: "#55E5A95C"

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "↻"
                            color: updMouse.containsMouse ? "#121418" : "#E5A95C"
                            font.pixelSize: 14
                            font.bold: true
                        }
                        Text {
                            text: "Check for Updates"
                            color: updMouse.containsMouse ? "#121418" : (darkMode ? "#F3F4F6" : "#181C24")
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }

                    MouseArea {
                        id: updMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.expanded = false
                            executable.exec("/usr/bin/vyom-updater")
                        }
                    }
                }

                QQC2.Button {
                    text: "Settings"
                    flat: true
                    onClicked: {
                        root.expanded = false
                        executable.exec("systemsettings")
                    }
                }
            }
        }
    }
}
