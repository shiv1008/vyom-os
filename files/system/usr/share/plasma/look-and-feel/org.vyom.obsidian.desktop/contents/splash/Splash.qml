import QtQuick

Rectangle {
    id: root
    color: "#000000"
    property int stage

    Item {
        id: centerStage
        anchors.centerIn: parent
        width: 420
        height: 460
        opacity: 0
        scale: 0.86

        Component.onCompleted: {
            introAnim.start()
        }

        ParallelAnimation {
            id: introAnim
            NumberAnimation { target: centerStage; property: "opacity"; from: 0; to: 1; duration: 650; easing.type: Easing.OutCubic }
            NumberAnimation { target: centerStage; property: "scale"; from: 0.86; to: 1.0; duration: 750; easing.type: Easing.OutBack }
        }

        // Rotating 3D-tilted golden & violet orbital light rings
        Image {
            id: orbitFx
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            width: 340
            height: 340
            source: "file:///usr/share/plymouth/themes/vyom-obsidian/orbit.png"
            smooth: true
            opacity: 0.82
            RotationAnimation on rotation {
                from: 0; to: 360; duration: 3600; loops: Animation.Infinite; running: true
            }
        }

        // High-res glowing Diamond-V Starting emblem
        Image {
            id: logoImg
            anchors.horizontalCenter: parent.horizontalCenter
            y: 22
            width: 320
            height: 320
            source: "file:///usr/share/plymouth/themes/vyom-obsidian/boot_logo.png"
            smooth: true

            SequentialAnimation on scale {
                loops: Animation.Infinite
                running: true
                NumberAnimation { from: 0.98; to: 1.03; duration: 1400; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.03; to: 0.98; duration: 1400; easing.type: Easing.InOutSine }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 356
            text: "VYOM OS"
            color: "#F4D37E"
            font.family: "Inter"
            font.pixelSize: 28
            font.weight: Font.Bold
            font.letterSpacing: 6
        }

        // Smooth glowing golden loading arc
        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 404
            width: 44
            height: 44
            source: "file:///usr/share/plymouth/themes/vyom-obsidian/spinner.png"
            smooth: true
            RotationAnimation on rotation {
                from: 0; to: 360; duration: 1200; loops: Animation.Infinite; running: true
            }
        }
    }
}
