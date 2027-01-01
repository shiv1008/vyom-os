import QtQuick

Rectangle {
    id: root
    color: "#000000"
    property int stage

    Item {
        id: centerStage
        anchors.centerIn: parent
        width: 340
        height: 360
        opacity: 0
        scale: 0.92

        Component.onCompleted: introAnim.start()

        ParallelAnimation {
            id: introAnim
            NumberAnimation { target: centerStage; property: "opacity"; from: 0; to: 1; duration: 550; easing.type: Easing.OutCubic }
            NumberAnimation { target: centerStage; property: "scale"; from: 0.92; to: 1.0; duration: 650; easing.type: Easing.OutCubic }
            NumberAnimation { target: rot3d; property: "angle"; from: -26; to: 0; duration: 850; easing.type: Easing.OutCubic }
        }

        // Crisp 4x-supersampled 3D-faceted Diamond-V Emblem (ZERO rectangular background!)
        Item {
            id: gemWrap
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            width: 240
            height: 240

            transform: Rotation {
                id: rot3d
                origin.x: gemWrap.width / 2
                origin.y: gemWrap.height / 2
                axis { x: 0; y: 1; z: 0 }
                angle: -26
            }

            Image {
                anchors.fill: parent
                source: "file:///usr/share/plymouth/themes/vyom-obsidian/emblem.png"
                smooth: true
                mipmap: true
            }

            // Subtle 3D specular facet gleam pulse
            Image {
                anchors.fill: parent
                source: "file:///usr/share/plymouth/themes/vyom-obsidian/emblem_gleam.png"
                smooth: true
                mipmap: true
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: true
                    NumberAnimation { from: 0.0; to: 0.85; duration: 1100; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.85; to: 0.0; duration: 1100; easing.type: Easing.InOutSine }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 266
            text: "VYOM OS"
            color: "#F4D37E"
            font.family: "Inter"
            font.pixelSize: 22
            font.weight: Font.DemiBold
            font.letterSpacing: 7
        }

        // Sleek macOS-style thin glowing gold progress bar driven by real Plasma boot stage (0..6)
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 312
            width: 200
            height: 4
            radius: 2
            color: Qt.rgba(1, 1, 1, 0.14)

            Rectangle {
                height: parent.height
                radius: 2
                width: Math.max(24, parent.width * Math.min(1.0, Math.max(0.15, (root.stage + 1) / 6.0)))
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#9C7CFF" }
                    GradientStop { position: 0.55; color: "#E8BC6C" }
                    GradientStop { position: 1.0; color: "#FFF0C2" }
                }
                Behavior on width {
                    NumberAnimation { duration: 380; easing.type: Easing.OutCubic }
                }
            }
        }
    }
}
