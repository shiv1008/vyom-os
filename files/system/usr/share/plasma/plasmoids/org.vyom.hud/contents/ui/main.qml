import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: hud
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Vyom OS // HUD & Calendar"
    toolTipSubText: hud.fullDateText + " — Click for Calendar"

    property int cpu: 0
    property real ramUsed: 0
    property real ramTotal: 0
    property real down: 0
    property real up: 0
    property string timeText: ""
    property string dateText: ""
    property string fullDateText: ""

    // Calendar month state
    property int calYear: (new Date()).getFullYear()
    property int calMonth: (new Date()).getMonth()
    property int todayYear: (new Date()).getFullYear()
    property int todayMonth: (new Date()).getMonth()
    property int todayDay: (new Date()).getDate()
    property var calendarCells: []

    function updateClock() {
        var now = new Date()
        hud.timeText = Qt.formatTime(now, "h:mm AP")
        hud.dateText = Qt.formatDate(now, "ddd, MMM d")
        hud.fullDateText = Qt.formatDate(now, "dddd, MMMM d, yyyy")
        if (now.getDate() !== hud.todayDay || now.getMonth() !== hud.todayMonth || now.getFullYear() !== hud.todayYear) {
            hud.todayYear = now.getFullYear()
            hud.todayMonth = now.getMonth()
            hud.todayDay = now.getDate()
            rebuildCalendar()
        }
    }

    function monthLabel(y, m) {
        return Qt.formatDate(new Date(y, m, 1), "MMMM yyyy")
    }

    function shiftMonth(delta) {
        var d = new Date(hud.calYear, hud.calMonth + delta, 1)
        hud.calYear = d.getFullYear()
        hud.calMonth = d.getMonth()
        rebuildCalendar()
    }

    function resetToday() {
        var now = new Date()
        hud.calYear = now.getFullYear()
        hud.calMonth = now.getMonth()
        rebuildCalendar()
    }

    function rebuildCalendar() {
        var firstDay = new Date(hud.calYear, hud.calMonth, 1).getDay()
        var daysInMonth = new Date(hud.calYear, hud.calMonth + 1, 0).getDate()
        var prevDays = new Date(hud.calYear, hud.calMonth, 0).getDate()
        var arr = []
        for (var i = 0; i < 42; i++) {
            var dayNum = i - firstDay + 1
            var inCur = true
            var isToday = false
            if (dayNum <= 0) {
                dayNum = prevDays + dayNum
                inCur = false
            } else if (dayNum > daysInMonth) {
                dayNum = dayNum - daysInMonth
                inCur = false
            } else {
                isToday = (hud.calYear === hud.todayYear && hud.calMonth === hud.todayMonth && dayNum === hud.todayDay)
            }
            arr.push({ day: dayNum, inMonth: inCur, today: isToday })
        }
        hud.calendarCells = arr
    }

    Component.onCompleted: {
        updateClock()
        rebuildCalendar()
    }

    onExpandedChanged: if (expanded) resetToday()

    function rate(b) {
        return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " KB/s"
    }

    Plasma5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            var p = (data["stdout"] || "").trim().split("|")
            if (p.length >= 5) {
                hud.cpu = Number(p[0])
                hud.ramUsed = Number(p[1])
                hud.ramTotal = Number(p[2])
                hud.down = Number(p[3])
                hud.up = Number(p[4])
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

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: hud.updateClock()
    }

    component Cell: ColumnLayout {
        id: cell
        property string label
        property string value
        property real fill: -1
        property color barColor: "#E8BC6C"
        property int cellWidth: 92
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

    // Compact Top HUD Bar: Brand | Live Clock & Date | CPU | RAM | NET
    compactRepresentation: MouseArea {
        Layout.minimumWidth: row.implicitWidth + Kirigami.Units.largeSpacing * 3
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        property bool wasExpanded: false
        onPressed: wasExpanded = hud.expanded
        onClicked: hud.expanded = !wasExpanded

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 14

            PlasmaComponents.Label {
                text: "VYOM OS"
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1.1
                color: "#E8BC6C"
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 18
                color: Qt.rgba(0.83, 0.69, 0.22, 0.34)
            }

            // Integrated Live Clock & Date Pill inside Top HUD
            RowLayout {
                spacing: 7
                Image {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18
                    source: Qt.resolvedUrl("../icons/vyom-calendar.svg")
                    sourceSize.width: 36; sourceSize.height: 36
                    smooth: true
                }
                PlasmaComponents.Label {
                    text: hud.timeText
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: "#FFFFFF"
                }
                PlasmaComponents.Label {
                    text: "·"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: "#E8BC6C"
                }
                PlasmaComponents.Label {
                    text: hud.dateText
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: "#CFD6EE"
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 18
                color: Qt.rgba(0.83, 0.69, 0.22, 0.34)
            }

            Cell { label: "CPU"; value: hud.cpu + "%"; fill: hud.cpu / 100; barColor: "#E8BC6C"; cellWidth: 68 }
            Cell {
                label: "RAM"
                value: hud.ramUsed.toFixed(1) + "/" + hud.ramTotal.toFixed(1) + "G"
                fill: hud.ramTotal > 0 ? hud.ramUsed / hud.ramTotal : 0
                barColor: "#9C7CFF"
                cellWidth: 112
            }
            Cell { label: "NET"; value: "↓" + hud.rate(hud.down) + " ↑" + hud.rate(hud.up); cellWidth: 148 }
        }
    }

    // Sleek Obsidian & Gold Interactive Calendar Popup
    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: 300
        Layout.preferredWidth: 300
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                PlasmaComponents.Label {
                    text: hud.timeText
                    font.pixelSize: 22
                    font.weight: Font.Bold
                    color: "#FFFFFF"
                }
                PlasmaComponents.Label {
                    text: hud.fullDateText
                    font.pixelSize: 11
                    color: "#E8BC6C"
                }
            }
            PlasmaComponents.Button {
                text: "Today"
                onClicked: hud.resetToday()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Qt.rgba(0.83, 0.69, 0.22, 0.25)
        }

        RowLayout {
            Layout.fillWidth: true
            PlasmaComponents.ToolButton {
                icon.name: "go-previous-symbolic"
                onClicked: hud.shiftMonth(-1)
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: hud.monthLabel(hud.calYear, hud.calMonth)
                font.pixelSize: 13
                font.weight: Font.Bold
                color: "#EEF2FF"
            }
            PlasmaComponents.ToolButton {
                icon.name: "go-next-symbolic"
                onClicked: hud.shiftMonth(1)
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 7
            rowSpacing: 4
            columnSpacing: 4

            Repeater {
                model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#E8BC6C"
                }
            }

            Repeater {
                model: hud.calendarCells
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    radius: 8
                    color: modelData.today ? "#D4AF37" : Qt.rgba(1, 1, 1, modelData.inMonth ? 0.04 : 0.0)
                    border.width: modelData.today ? 0 : (modelData.inMonth ? 0 : 0)
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: modelData.day
                        font.pixelSize: 11
                        font.weight: modelData.today ? Font.Bold : Font.Normal
                        color: modelData.today ? "#0D0F18" : (modelData.inMonth ? "#EEF2FF" : "#5A627E")
                    }
                }
            }
        }
    }
}
