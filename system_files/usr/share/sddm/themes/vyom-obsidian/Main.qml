import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0C0E13"

    property string selectedUser: userModel.lastUser
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorText: ""

    Connections {
        target: sddm
        function onLoginFailed() {
            errorText = "Incorrect password. Try again."
            passwordInput.text = ""
            passwordInput.focus = true
        }
        function onLoginSucceeded() {
            errorText = ""
        }
    }

    // Full-bleed twilight mountain backdrop
    Image {
        id: bgImage
        anchors.fill: parent
        source: config.background || "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Subtle dark vignette for effortless readability
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#550B0D12" }
            GradientStop { position: 0.5; color: "#280B0D12" }
            GradientStop { position: 1.0; color: "#88080A0E" }
        }
    }

    // Large thin top-center clock
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Math.max(48, parent.height * 0.11)
        spacing: 6

        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(new Date(), "hh:mm")
            color: "#F5F7FA"
            font.family: config.font || "Inter"
            font.pixelSize: 82
            font.weight: Font.Light
        }

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            color: "#D4DAE3"
            font.family: config.font || "Inter"
            font.pixelSize: 20
            font.weight: Font.Normal
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                var now = new Date()
                clockText.text = Qt.formatTime(now, "hh:mm")
                dateText.text = Qt.formatDate(now, "dddd, MMMM d")
            }
        }
    }

    // Centered Obsidian Frosted-Glass Login Card
    Rectangle {
        id: loginCard
        width: 360
        height: 360
        radius: 22
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 55
        color: "#CC14171E"
        border.width: 1
        border.color: "#44E5A95C"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 14

            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 146
                Layout.preferredHeight: 146
                source: config.logo || "/usr/share/vyom/assets/vyom-emblem.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: selectedUser && selectedUser.length > 0 ? selectedUser : "Vyom OS"
                color: "#F3F4F6"
                font.family: config.font || "Inter"
                font.pixelSize: 20
                font.weight: Font.Medium
            }

            // Rounded translucent password pill
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                radius: 23
                color: "#22FFFFFF"
                border.width: 1
                border.color: passwordInput.activeFocus ? "#CCE5A95C" : "#33FFFFFF"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 6
                    spacing: 8

                    TextInput {
                        id: passwordInput
                        Layout.fillWidth: true
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        color: "#FFFFFF"
                        font.family: config.font || "Inter"
                        font.pixelSize: 15
                        focus: true
                        verticalAlignment: TextInput.AlignVCenter
                        onAccepted: sddm.login(selectedUser, passwordInput.text, sessionIndex)

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Enter password"
                            color: "#88CBD5E1"
                            font.family: config.font || "Inter"
                            font.pixelSize: 14
                            visible: !passwordInput.text
                        }
                    }

                    Rectangle {
                        width: 34
                        height: 34
                        radius: 17
                        color: submitMouse.containsMouse ? "#E5A95C" : "#B8D0D6DF"

                        Text {
                            anchors.centerIn: parent
                            text: "→"
                            color: "#121418"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        MouseArea {
                            id: submitMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sddm.login(selectedUser, passwordInput.text, sessionIndex)
                        }
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: errorText
                color: "#F87171"
                font.family: config.font || "Inter"
                font.pixelSize: 12
                visible: errorText.length > 0
            }
        }
    }

    // Discreet bottom-right power controls (Sleep, Restart, Shut Down)
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 32
        anchors.bottomMargin: 28
        spacing: 14

        Repeater {
            model: [
                { icon: "☾", tip: "Sleep", action: function() { sddm.suspend() } },
                { icon: "↻", tip: "Restart", action: function() { sddm.reboot() } },
                { icon: "⏻", tip: "Shut Down", action: function() { sddm.powerOff() } }
            ]

            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: btnMa.containsMouse ? "#44E5A95C" : "#6614171E"
                border.width: 1
                border.color: btnMa.containsMouse ? "#AAE5A95C" : "#22FFFFFF"

                Text {
                    anchors.centerIn: parent
                    text: modelData.icon
                    color: "#E5E7EB"
                    font.pixelSize: 16
                }

                MouseArea {
                    id: btnMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: modelData.action()
                }
            }
        }
    }
}
