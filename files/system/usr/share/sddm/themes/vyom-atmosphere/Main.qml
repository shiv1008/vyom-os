import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    width: 1920
    height: 1080

    property int sessionIndex: 0
    property int userIndex: 0

    Image {
        anchors.fill: parent
        source: config.background || "background.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        anchors.fill: parent
        color: "#1B2420"
        opacity: 0.28
    }

    Rectangle {
        id: card
        width: 390
        height: 430
        radius: 28
        anchors.centerIn: parent
        color: "#8C303934"
        border.color: "#B8E6C690"
        border.width: 1.4

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 14

            Image {
                source: config.emblem || "emblem.png"
                Layout.preferredWidth: 112
                Layout.preferredHeight: 112
                Layout.alignment: Qt.AlignHCenter
                fillMode: Image.PreserveAspectFit
            }

            Text {
                id: clockText
                Layout.alignment: Qt.AlignHCenter
                color: "#F8F4E8"
                font.pixelSize: 28
                font.weight: Font.DemiBold
                text: Qt.formatTime(new Date(), "hh:mm AP")
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                color: "#DCE0D6"
                font.pixelSize: 13
                text: Qt.formatDate(new Date(), "dddd, MMM d")
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                radius: 12
                color: "#551E2622"
                border.color: "#66E2BC80"
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    color: "#F2EFE6"
                    font.pixelSize: 14
                    text: {
                        if (typeof userModel !== "undefined" && userModel.lastUser) {
                            return userModel.lastUser
                        }
                        return "User"
                    }
                }
            }

            TextField {
                id: pwField
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                echoMode: TextInput.Password
                placeholderText: "Password"
                placeholderTextColor: "#B6BEB6"
                color: "#FAF7F0"
                font.pixelSize: 14
                focus: true
                background: Rectangle {
                    radius: 12
                    color: "#6618201D"
                    border.color: pwField.activeFocus ? "#E2BC80" : "#55E8E4D8"
                    border.width: 1.2
                }
                onAccepted: doLogin()
            }

            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                text: "Enter Atmosphere"
                background: Rectangle {
                    radius: 12
                    color: parent.hovered ? "#ECC98E" : "#DEC086"
                }
                contentItem: Text {
                    text: parent.text
                    color: "#1B221D"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: doLogin()
            }

            Text {
                id: errMsg
                Layout.alignment: Qt.AlignHCenter
                color: "#F2B6AE"
                font.pixelSize: 12
                text: ""
            }
        }
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: clockText.text = Qt.formatTime(new Date(), "hh:mm AP")
    }

    function doLogin() {
        var u = (typeof userModel !== "undefined" && userModel.lastUser) ? userModel.lastUser : ""
        if (typeof sddm !== "undefined") {
            sddm.login(u, pwField.text, root.sessionIndex)
        }
    }

    Connections {
        target: (typeof sddm !== "undefined") ? sddm : null
        function onLoginFailed() {
            errMsg.text = "Incorrect password — try again."
            pwField.text = ""
        }
    }
}
