import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: omni
    preferredRepresentation: compactRepresentation
    toolTipMainText: omni.expanded ? "" : "Vyom OmniBar"
    toolTipSubText: omni.expanded ? "" : "Search apps, files, web, terminal commands or AI (Super+Space)"

    readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    property string activeMode: "all"   // all | web | term | ai

    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: "HUD: Toggle Auto-Hide"; icon.name: "view-hidden"; onTriggered: exec.connectSource("/usr/bin/vyom-panel-ctrl hud-hide toggle") },
        PlasmaCore.Action { text: "Move HUD to Top";       icon.name: "go-up-symbolic"; onTriggered: exec.connectSource("/usr/bin/vyom-panel-ctrl hud-pos top") },
        PlasmaCore.Action { text: "Move HUD to Bottom";    icon.name: "go-down-symbolic"; onTriggered: exec.connectSource("/usr/bin/vyom-panel-ctrl hud-pos bottom") },
        PlasmaCore.Action { text: "Move HUD to Left";      icon.name: "go-previous-symbolic"; onTriggered: exec.connectSource("/usr/bin/vyom-panel-ctrl hud-pos left") },
        PlasmaCore.Action { text: "Move HUD to Right";     icon.name: "go-next-symbolic"; onTriggered: exec.connectSource("/usr/bin/vyom-panel-ctrl hud-pos right") },
        PlasmaCore.Action { text: "Open Vyom Customizer..."; icon.name: "vyom-customizer"; onTriggered: exec.connectSource("/usr/bin/vyom-customizer") }
    ]
    property string queryText: ""
    property var results: []
    property int selectedIndex: 0

    function shellQuote(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'"
    }

    function fetchResults() {
        var cmd = "/usr/bin/vyom-omni-helper search " + shellQuote(omni.activeMode) + " " + shellQuote(omni.queryText)
        exec.connectSource(cmd)
    }

    function triggerAction(act) {
        if (!act) return
        omni.expanded = false
        exec.connectSource("/usr/bin/vyom-omni-helper run " + shellQuote(act))
    }

    Plasma5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            if (source.indexOf("/usr/bin/vyom-omni-helper search ") === 0) {
                try {
                    var parsed = JSON.parse(data["stdout"] || "[]")
                    omni.results = parsed
                    omni.selectedIndex = 0
                } catch (e) {
                    omni.results = []
                }
            }
            disconnectSource(source)
        }
    }

    Timer {
        id: searchDebounce
        interval: 120
        onTriggered: omni.fetchResults()
    }

    onExpandedChanged: {
        if (expanded) {
            omni.fetchResults()
            focusTimer.restart()
        }
    }

    Timer {
        id: focusTimer
        interval: 60
        onTriggered: if (omni.fullRepresentationItem && omni.fullRepresentationItem.focusSearch) omni.fullRepresentationItem.focusSearch()
    }

    // Bottom-Left Floating Pill: Sleek Obsidian & Gold OmniSearch Trigger
    compactRepresentation: MouseArea {
        Layout.minimumWidth: omni.isVertical ? 40 : 214
        Layout.preferredWidth: omni.isVertical ? 44 : 214
        Layout.maximumWidth: omni.isVertical ? 54 : 224
        Layout.minimumHeight: omni.isVertical ? 40 : 32
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        property bool wasExpanded: false
        onPressed: wasExpanded = omni.expanded
        onClicked: { exec.connectSource("/usr/bin/vyom-sound-event click"); omni.expanded = !wasExpanded }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 10
            color: parent.containsMouse || omni.expanded ? Qt.rgba(0.91, 0.74, 0.43, 0.14) : "transparent"
            border.width: omni.expanded ? 1 : 0
            border.color: Qt.rgba(0.91, 0.74, 0.43, 0.45)
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 8

            Kirigami.Icon {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                source: "vyom-search"
            }

            PlasmaComponents.Label {
                visible: !omni.isVertical
                Layout.fillWidth: true
                text: "Search Vyom..."
                font.pixelSize: 12
                font.weight: Font.Medium
                color: "#CFD6EE"
                elide: Text.ElideRight
            }

            Rectangle {
                visible: !omni.isVertical
                Layout.preferredHeight: 20
                Layout.preferredWidth: 52
                radius: 6
                color: Qt.rgba(1, 1, 1, 0.06)
                border.width: 1
                border.color: Qt.rgba(0.83, 0.69, 0.22, 0.32)
                PlasmaComponents.Label {
                    anchors.centerIn: parent
                    text: "⌘ Space"
                    font.pixelSize: 9
                    font.weight: Font.Bold
                    color: "#E8BC6C"
                }
            }
        }
    }

    // Master Search, Web, Terminal & AI Popup Hub
    fullRepresentation: ColumnLayout {
        id: popupRoot
        Layout.minimumWidth: 500
        Layout.preferredWidth: 500
        Layout.minimumHeight: 410
        Layout.preferredHeight: 410
        spacing: 9

        function focusSearch() {
            searchField.forceActiveFocus()
            searchField.selectAll()
        }

        // 1. Header + Mode Switcher Chips (All | Web | Terminal | Vyom AI)
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Kirigami.Icon {
                Layout.preferredWidth: 20; Layout.preferredHeight: 20
                source: "vyom-search"
            }
            PlasmaComponents.Label {
                text: "VYOM OMNIBAR"
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1.0
                color: "#E8BC6C"
            }
            Item { Layout.fillWidth: true }

            Repeater {
                model: [
                    { id: "all",  label: "All" },
                    { id: "web",  label: "Web" },
                    { id: "term", label: "Terminal" },
                    { id: "ai",   label: "Vyom AI" }
                ]
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: chipLbl.implicitWidth + 16
                    radius: 12
                    color: omni.activeMode === modelData.id ? "#D4AF37" : Qt.rgba(1, 1, 1, 0.06)
                    border.width: 1
                    border.color: omni.activeMode === modelData.id ? "#F6D88F" : Qt.rgba(0.83, 0.69, 0.22, 0.25)

                    PlasmaComponents.Label {
                        id: chipLbl
                        anchors.centerIn: parent
                        text: modelData.label
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        color: omni.activeMode === modelData.id ? "#0D0F18" : "#CFD6EE"
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            omni.activeMode = modelData.id
                            omni.fetchResults()
                            searchField.forceActiveFocus()
                        }
                    }
                }
            }
        }

        // 2. Sculpted Master Input Box
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 12
            color: Qt.rgba(1, 1, 1, 0.055)
            border.width: 1.2
            border.color: searchField.activeFocus ? "#E8BC6C" : Qt.rgba(0.83, 0.69, 0.22, 0.35)

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 8

                TextInput {
                    id: searchField
                    Layout.fillWidth: true
                    color: "#FFFFFF"
                    selectionColor: "#9C7CFF"
                    font.pixelSize: 14
                    text: omni.queryText
                    clip: true

                    PlasmaComponents.Label {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        visible: searchField.text.length === 0
                        color: "#7E86A4"
                        font.pixelSize: 13
                        text: omni.activeMode === "web"  ? "Type anything to search Google / DuckDuckGo..."
                            : omni.activeMode === "term" ? "Type a Linux command (e.g. vyom-doctor, sudo bootc upgrade)..."
                            : omni.activeMode === "ai"   ? "Ask your private local Vyom AI..."
                            : "Search apps, files, web, math, or commands (restart, shutdown)..."
                    }

                    onTextChanged: {
                        omni.queryText = text
                        searchDebounce.restart()
                    }
                    Keys.onDownPressed: {
                        if (omni.results.length > 0) omni.selectedIndex = (omni.selectedIndex + 1) % omni.results.length
                    }
                    Keys.onUpPressed: {
                        if (omni.results.length > 0) omni.selectedIndex = (omni.selectedIndex - 1 + omni.results.length) % omni.results.length
                    }
                    Keys.onReturnPressed: (event) => {
                        if (event.modifiers & Qt.ShiftModifier && omni.queryText.trim().length > 0) {
                            omni.triggerAction("web:https://www.google.com/search?q=" + encodeURIComponent(omni.queryText.trim()))
                        } else if (omni.results.length > omni.selectedIndex) {
                            omni.triggerAction(omni.results[omni.selectedIndex].action)
                        }
                    }
                    Keys.onEscapePressed: omni.expanded = false
                }

                PlasmaComponents.ToolButton {
                    visible: searchField.text.length > 0
                    icon.name: "edit-clear-symbolic"
                    onClicked: { searchField.text = ""; searchField.forceActiveFocus() }
                }
            }
        }

        // 3. Live Results List
        ListView {
            id: resultList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 5
            model: omni.results

            delegate: Rectangle {
                width: resultList.width
                height: 48
                radius: 11
                property bool isSel: index === omni.selectedIndex
                color: isSel ? Qt.rgba(0.83, 0.69, 0.22, 0.20)
                             : (rowMa.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.035))
                border.width: 1
                border.color: isSel ? "#E8BC6C" : Qt.rgba(1, 1, 1, 0.06)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    Kirigami.Icon {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24
                        source: modelData.icon || "vyom-search"
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: modelData.title
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: "#FFFFFF"
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: modelData.subtitle
                            elide: Text.ElideRight
                            font.pixelSize: 10
                            color: "#9EA6C2"
                        }
                    }
                    Rectangle {
                        Layout.preferredHeight: 20
                        Layout.preferredWidth: badgeLbl.implicitWidth + 12
                        radius: 6
                        color: modelData.kind === "WEB" ? Qt.rgba(0.61, 0.49, 1.0, 0.22)
                             : modelData.kind === "TERM" ? Qt.rgba(0.91, 0.74, 0.43, 0.22)
                             : Qt.rgba(1, 1, 1, 0.07)
                        PlasmaComponents.Label {
                            id: badgeLbl
                            anchors.centerIn: parent
                            text: modelData.kind
                            font.pixelSize: 9
                            font.weight: Font.Bold
                            color: modelData.kind === "WEB" ? "#D2C2FF" : "#E8BC6C"
                        }
                    }
                }

                MouseArea {
                    id: rowMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: omni.selectedIndex = index
                    onClicked: omni.triggerAction(modelData.action)
                }
            }
        }

        // 4. Compact Hint Footer
        RowLayout {
            Layout.fillWidth: true
            PlasmaComponents.Label {
                text: "Enter: Run   ·   Shift+Enter: Web Search   ·   Prefix > for Terminal   ·   ai: for Local AI"
                font.pixelSize: 9
                color: "#8E96B4"
            }
        }
    }
}
