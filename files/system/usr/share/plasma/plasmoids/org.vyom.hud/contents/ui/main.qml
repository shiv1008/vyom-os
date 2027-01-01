import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: hud
    preferredRepresentation: compactRepresentation
    // Prevent overlapping Plasma tooltip when popup is open
    toolTipMainText: hud.expanded ? "" : "Vyom OS // Live HUD"
    toolTipSubText: hud.expanded ? "" : "Click Time, CPU, RAM, NET, or VYOM OS for dedicated details"

    // Dedicated popup view: "sys" | "clock" | "cpu" | "ram" | "net"
    property string activeView: "clock"

    property int cpu: 0
    property real ramUsed: 0
    property real ramTotal: 0
    property real down: 0
    property real up: 0
    property string timeText: ""
    property string timeSecText: ""
    property string dateText: ""
    property string fullDateText: ""

    // On-demand detailed telemetry objects
    property var sysInfo: ({ os: "Vyom OS 3.1", kernel: "—", host: "vyom-os", uptime: "—", mode: "Standard", ram: "—" })
    property var cpuInfo: ({ model: "Loading...", cores: "—", freq: "—", load: "—", temp: "N/A", procs: [] })
    property var ramInfo: ({ pct: 0, used: "—", avail: "—", total: "—", cached: "—", swap: "—", procs: [] })
    property var netInfo: ({ iface: "—", state: "Checking...", ip: "—", rx_total: "0 B", tx_total: "0 B" })

    // Calendar month state
    property int calYear: (new Date()).getFullYear()
    property int calMonth: (new Date()).getMonth()
    property int todayYear: (new Date()).getFullYear()
    property int todayMonth: (new Date()).getMonth()
    property int todayDay: (new Date()).getDate()
    property var calendarCells: []

    function openSegment(seg) {
        if (hud.expanded && hud.activeView === seg) {
            hud.expanded = false
        } else {
            hud.activeView = seg
            if (seg === "clock") hud.resetToday()
            else hud.fetchDetail(seg)
            hud.expanded = true
        }
    }

    function fetchDetail(seg) {
        if (seg === "sys" || seg === "cpu" || seg === "ram" || seg === "net") {
            exec.connectSource("/usr/bin/vyom-hud-stats detail " + seg)
        }
    }

    function runCmd(cmd) {
        exec.connectSource(cmd)
    }

    function updateClock() {
        var now = new Date()
        hud.timeText = Qt.formatTime(now, "h:mm AP")
        hud.timeSecText = Qt.formatTime(now, "h:mm:ss AP")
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

    function rate(b) {
        return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " KB/s"
    }

    Plasma5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            var out = (data["stdout"] || "").trim()
            if (source === "/usr/bin/vyom-hud-stats") {
                var p = out.split("|")
                if (p.length >= 5) {
                    hud.cpu = Number(p[0])
                    hud.ramUsed = Number(p[1])
                    hud.ramTotal = Number(p[2])
                    hud.down = Number(p[3])
                    hud.up = Number(p[4])
                }
            } else if (source.indexOf("/usr/bin/vyom-hud-stats detail ") === 0) {
                var which = source.slice("/usr/bin/vyom-hud-stats detail ".length)
                try {
                    var parsed = JSON.parse(out)
                    if (which === "sys") hud.sysInfo = parsed
                    else if (which === "cpu") hud.cpuInfo = parsed
                    else if (which === "ram") hud.ramInfo = parsed
                    else if (which === "net") hud.netInfo = parsed
                } catch (e) {}
            }
            disconnectSource(source)
        }
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            exec.connectSource("/usr/bin/vyom-hud-stats")
            if (hud.expanded && hud.activeView !== "clock") {
                hud.fetchDetail(hud.activeView)
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: hud.updateClock()
    }

    component InfoRow: RowLayout {
        property string k: ""
        property string v: ""
        property color valColor: "#EEF2FF"
        Layout.fillWidth: true
        PlasmaComponents.Label { Layout.fillWidth: true; text: k; font.pixelSize: 11; color: "#9EA6C2" }
        PlasmaComponents.Label { text: v; font.pixelSize: 11; font.weight: Font.DemiBold; color: valColor; elide: Text.ElideRight; Layout.maximumWidth: 190 }
    }

    component CellButton: MouseArea {
        id: cb
        property string segId: ""
        property string label: ""
        property string value: ""
        property real fill: -1
        property color barColor: "#E8BC6C"
        property int cellWidth: 92

        Layout.preferredWidth: cellWidth + 12
        Layout.minimumWidth: cellWidth + 12
        Layout.maximumWidth: cellWidth + 12
        Layout.preferredHeight: 30
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: hud.openSegment(cb.segId)

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: (hud.expanded && hud.activeView === cb.segId) ? Qt.rgba(0.91, 0.74, 0.43, 0.22)
                 : (cb.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
            border.width: (hud.expanded && hud.activeView === cb.segId) ? 1 : 0
            border.color: Qt.rgba(0.91, 0.74, 0.43, 0.55)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.topMargin: 4
            anchors.bottomMargin: 4
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                PlasmaComponents.Label {
                    text: cb.label
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#E8BC6C"
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: cb.value
                    font.pixelSize: 11
                    color: "#EEF2FF"
                    elide: Text.ElideRight
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 3
                radius: 2
                opacity: cb.fill < 0 ? 0 : 1
                color: Qt.rgba(1, 1, 1, 0.12)
                Rectangle {
                    height: parent.height
                    radius: 2
                    width: parent.width * Math.max(0, Math.min(1, cb.fill))
                    color: cb.barColor
                }
            }
        }
    }

    // =========================================================================
    // COMPACT TOP HUD BAR — 5 SEPARATE CLICKABLE SEGMENTS
    // =========================================================================
    compactRepresentation: Item {
        Layout.minimumWidth: row.implicitWidth + 24
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 8

            // 1. VYOM OS Segment -> System Overview Popup
            MouseArea {
                id: sysBtn
                Layout.preferredWidth: sysLbl.implicitWidth + 14
                Layout.preferredHeight: 30
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: hud.openSegment("sys")

                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: (hud.expanded && hud.activeView === "sys") ? Qt.rgba(0.91, 0.74, 0.43, 0.22)
                         : (sysBtn.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
                    border.width: (hud.expanded && hud.activeView === "sys") ? 1 : 0
                    border.color: Qt.rgba(0.91, 0.74, 0.43, 0.55)
                }
                PlasmaComponents.Label {
                    id: sysLbl
                    anchors.centerIn: parent
                    text: "VYOM OS"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 1.1
                    color: "#E8BC6C"
                }
            }

            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 16; color: Qt.rgba(0.83, 0.69, 0.22, 0.30) }

            // 2. Time & Date Segment -> Calendar & Clock Popup ONLY
            MouseArea {
                id: clkBtn
                Layout.preferredWidth: clkRow.implicitWidth + 14
                Layout.preferredHeight: 30
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: hud.openSegment("clock")

                Rectangle {
                    anchors.fill: parent; radius: 8
                    color: (hud.expanded && hud.activeView === "clock") ? Qt.rgba(0.91, 0.74, 0.43, 0.22)
                         : (clkBtn.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
                    border.width: (hud.expanded && hud.activeView === "clock") ? 1 : 0
                    border.color: Qt.rgba(0.91, 0.74, 0.43, 0.55)
                }
                RowLayout {
                    id: clkRow
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        Layout.preferredWidth: 18; Layout.preferredHeight: 18
                        source: Qt.resolvedUrl("../icons/vyom-calendar.svg")
                        sourceSize.width: 36; sourceSize.height: 36; smooth: true
                    }
                    PlasmaComponents.Label {
                        text: hud.timeText
                        font.pixelSize: 12; font.weight: Font.Bold; color: "#FFFFFF"
                    }
                    PlasmaComponents.Label {
                        text: "·"; font.pixelSize: 12; font.weight: Font.Bold; color: "#E8BC6C"
                    }
                    PlasmaComponents.Label {
                        text: hud.dateText
                        font.pixelSize: 11; font.weight: Font.Medium; color: "#CFD6EE"
                    }
                }
            }

            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 16; color: Qt.rgba(0.83, 0.69, 0.22, 0.30) }

            // 3. CPU Segment -> CPU Data Popup ONLY
            CellButton {
                segId: "cpu"; label: "CPU"; value: hud.cpu + "%"
                fill: hud.cpu / 100; barColor: "#E8BC6C"; cellWidth: 66
            }

            // 4. RAM Segment -> RAM Data Popup ONLY
            CellButton {
                segId: "ram"; label: "RAM"
                value: hud.ramUsed.toFixed(1) + "/" + hud.ramTotal.toFixed(1) + "G"
                fill: hud.ramTotal > 0 ? hud.ramUsed / hud.ramTotal : 0
                barColor: "#9C7CFF"; cellWidth: 110
            }

            // 5. NET Segment -> Network Speed & Data Popup ONLY
            CellButton {
                segId: "net"; label: "NET"
                value: "↓" + hud.rate(hud.down) + " ↑" + hud.rate(hud.up)
                cellWidth: 146
            }
        }
    }

    // =========================================================================
    // DEDICATED PER-SEGMENT POPUPS
    // =========================================================================
    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: 320
        Layout.preferredWidth: 320
        Layout.maximumWidth: 340
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: 10

        // ---------------------------------------------------------------------
        // VIEW 1: TIME & CALENDAR ONLY
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: hud.activeView === "clock"
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 1
                    PlasmaComponents.Label { text: hud.timeSecText; font.pixelSize: 22; font.weight: Font.Bold; color: "#FFFFFF" }
                    PlasmaComponents.Label { text: hud.fullDateText; font.pixelSize: 11; color: "#E8BC6C" }
                }
                PlasmaComponents.Button { text: "Today"; onClicked: hud.resetToday() }
            }

            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Qt.rgba(0.83, 0.69, 0.22, 0.25) }

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.ToolButton { icon.name: "go-previous-symbolic"; onClicked: hud.shiftMonth(-1) }
                PlasmaComponents.Label {
                    Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                    text: hud.monthLabel(hud.calYear, hud.calMonth)
                    font.pixelSize: 13; font.weight: Font.Bold; color: "#EEF2FF"
                }
                PlasmaComponents.ToolButton { icon.name: "go-next-symbolic"; onClicked: hud.shiftMonth(1) }
            }

            GridLayout {
                Layout.fillWidth: true; columns: 7; rowSpacing: 4; columnSpacing: 4
                Repeater {
                    model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                    PlasmaComponents.Label {
                        Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                        text: modelData; font.pixelSize: 10; font.weight: Font.Bold; color: "#E8BC6C"
                    }
                }
                Repeater {
                    model: hud.calendarCells
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 28; radius: 8
                        color: modelData.today ? "#D4AF37" : Qt.rgba(1, 1, 1, modelData.inMonth ? 0.04 : 0.0)
                        PlasmaComponents.Label {
                            anchors.centerIn: parent; text: modelData.day; font.pixelSize: 11
                            font.weight: modelData.today ? Font.Bold : Font.Normal
                            color: modelData.today ? "#0D0F18" : (modelData.inMonth ? "#EEF2FF" : "#5A627E")
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 2: CPU DATA ONLY
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: hud.activeView === "cpu"
            Layout.fillWidth: true
            spacing: 9

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.Label { Layout.fillWidth: true; text: "CPU TELEMETRY"; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 0.9; color: "#E8BC6C" }
                PlasmaComponents.Label { text: hud.cpu + "%"; font.pixelSize: 16; font.weight: Font.Bold; color: "#FFFFFF" }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 8; radius: 4; color: Qt.rgba(1, 1, 1, 0.12)
                Rectangle {
                    height: parent.height; radius: 4
                    width: parent.width * Math.max(0.03, Math.min(1, hud.cpu / 100.0))
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#C89B3C" }
                        GradientStop { position: 1.0; color: "#F4D37E" }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: cpuCardCol.implicitHeight + 18; radius: 12
                color: Qt.rgba(1, 1, 1, 0.045); border.width: 1; border.color: Qt.rgba(0.83, 0.69, 0.22, 0.22)
                ColumnLayout {
                    id: cpuCardCol; anchors.fill: parent; anchors.margins: 9; spacing: 4
                    InfoRow { k: "Processor"; v: hud.cpuInfo.model || "—" }
                    InfoRow { k: "Cores / Clock"; v: (hud.cpuInfo.cores || "—") + " threads · " + (hud.cpuInfo.freq || "Auto"); valColor: "#E8BC6C" }
                    InfoRow { k: "Load Avg"; v: hud.cpuInfo.load || "—" }
                    InfoRow { k: "Temperature"; v: hud.cpuInfo.temp || "N/A"; valColor: "#5EDA9A" }
                }
            }

            PlasmaComponents.Label { text: "TOP CPU PROCESSES"; font.pixelSize: 10; font.weight: Font.Bold; color: "#9EA6C2" }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 4
                Repeater {
                    model: hud.cpuInfo.procs || []
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 28; radius: 7
                        color: Qt.rgba(1, 1, 1, 0.04)
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 9; anchors.rightMargin: 9
                            PlasmaComponents.Label { Layout.fillWidth: true; text: modelData.name; elide: Text.ElideRight; font.pixelSize: 11; color: "#EEF2FF" }
                            PlasmaComponents.Label { text: modelData.val; font.pixelSize: 11; font.weight: Font.Bold; color: "#E8BC6C" }
                        }
                    }
                }
            }

            PlasmaComponents.Button {
                Layout.fillWidth: true; text: "Open System Monitor"
                onClicked: { hud.expanded = false; hud.runCmd("plasma-systemmonitor") }
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 3: RAM / MEMORY DATA ONLY
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: hud.activeView === "ram"
            Layout.fillWidth: true
            spacing: 9

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.Label { Layout.fillWidth: true; text: "MEMORY (RAM)"; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 0.9; color: "#B89EFF" }
                PlasmaComponents.Label { text: (hud.ramInfo.pct || 0) + "%"; font.pixelSize: 16; font.weight: Font.Bold; color: "#FFFFFF" }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 8; radius: 4; color: Qt.rgba(1, 1, 1, 0.12)
                Rectangle {
                    height: parent.height; radius: 4
                    width: parent.width * Math.max(0.03, Math.min(1, (hud.ramInfo.pct || 0) / 100.0))
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#7B5CE6" }
                        GradientStop { position: 1.0; color: "#C2ADFF" }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: ramCardCol.implicitHeight + 18; radius: 12
                color: Qt.rgba(1, 1, 1, 0.045); border.width: 1; border.color: Qt.rgba(0.61, 0.49, 1.0, 0.28)
                ColumnLayout {
                    id: ramCardCol; anchors.fill: parent; anchors.margins: 9; spacing: 4
                    InfoRow { k: "Used / Total"; v: (hud.ramInfo.used || "—") + " / " + (hud.ramInfo.total || "—"); valColor: "#D2C2FF" }
                    InfoRow { k: "Available"; v: hud.ramInfo.avail || "—"; valColor: "#5EDA9A" }
                    InfoRow { k: "Cached & Buffers"; v: hud.ramInfo.cached || "—" }
                    InfoRow { k: "ZRAM / Swap"; v: hud.ramInfo.swap || "—"; valColor: "#E8BC6C" }
                }
            }

            PlasmaComponents.Label { text: "TOP MEMORY APPS"; font.pixelSize: 10; font.weight: Font.Bold; color: "#9EA6C2" }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 4
                Repeater {
                    model: hud.ramInfo.procs || []
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 28; radius: 7
                        color: Qt.rgba(1, 1, 1, 0.04)
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 9; anchors.rightMargin: 9
                            PlasmaComponents.Label { Layout.fillWidth: true; text: modelData.name; elide: Text.ElideRight; font.pixelSize: 11; color: "#EEF2FF" }
                            PlasmaComponents.Label { text: modelData.val; font.pixelSize: 11; font.weight: Font.Bold; color: "#D2C2FF" }
                        }
                    }
                }
            }

            PlasmaComponents.Button {
                Layout.fillWidth: true; text: "Open System Monitor"
                onClicked: { hud.expanded = false; hud.runCmd("plasma-systemmonitor") }
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 4: NETWORK SPEED & INTERFACE DATA ONLY
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: hud.activeView === "net"
            Layout.fillWidth: true
            spacing: 9

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.Label { Layout.fillWidth: true; text: "NETWORK TRAFFIC"; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 0.9; color: "#E8BC6C" }
                PlasmaComponents.Label { text: hud.netInfo.state || "—"; font.pixelSize: 11; font.weight: Font.Bold; color: "#5EDA9A" }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 54; radius: 11
                    color: Qt.rgba(0.91, 0.74, 0.43, 0.12); border.width: 1; border.color: Qt.rgba(0.91, 0.74, 0.43, 0.35)
                    ColumnLayout {
                        anchors.centerIn: parent; spacing: 2
                        PlasmaComponents.Label { Layout.alignment: Qt.AlignHCenter; text: "DOWNLOAD"; font.pixelSize: 9; font.weight: Font.Bold; color: "#E8BC6C" }
                        PlasmaComponents.Label { Layout.alignment: Qt.AlignHCenter; text: "↓ " + hud.rate(hud.down); font.pixelSize: 13; font.weight: Font.Bold; color: "#FFFFFF" }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 54; radius: 11
                    color: Qt.rgba(0.61, 0.49, 1.0, 0.12); border.width: 1; border.color: Qt.rgba(0.61, 0.49, 1.0, 0.35)
                    ColumnLayout {
                        anchors.centerIn: parent; spacing: 2
                        PlasmaComponents.Label { Layout.alignment: Qt.AlignHCenter; text: "UPLOAD"; font.pixelSize: 9; font.weight: Font.Bold; color: "#D2C2FF" }
                        PlasmaComponents.Label { Layout.alignment: Qt.AlignHCenter; text: "↑ " + hud.rate(hud.up); font.pixelSize: 13; font.weight: Font.Bold; color: "#FFFFFF" }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: netCardCol.implicitHeight + 18; radius: 12
                color: Qt.rgba(1, 1, 1, 0.045); border.width: 1; border.color: Qt.rgba(0.83, 0.69, 0.22, 0.22)
                ColumnLayout {
                    id: netCardCol; anchors.fill: parent; anchors.margins: 9; spacing: 4
                    InfoRow { k: "Interface"; v: hud.netInfo.iface || "—"; valColor: "#E8BC6C" }
                    InfoRow { k: "Local IP"; v: hud.netInfo.ip || "—" }
                    InfoRow { k: "Session Received"; v: hud.netInfo.rx_total || "0 B"; valColor: "#5EDA9A" }
                    InfoRow { k: "Session Sent"; v: hud.netInfo.tx_total || "0 B"; valColor: "#D2C2FF" }
                }
            }

            PlasmaComponents.Button {
                Layout.fillWidth: true; text: "Network Settings"
                onClicked: { hud.expanded = false; hud.runCmd("/usr/bin/vyom-cc-helper net-settings") }
            }
        }

        // ---------------------------------------------------------------------
        // VIEW 5: VYOM OS SYSTEM OVERVIEW ONLY
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: hud.activeView === "sys"
            Layout.fillWidth: true
            spacing: 9

            PlasmaComponents.Label { text: "VYOM OS // SYSTEM OVERVIEW"; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 0.9; color: "#E8BC6C" }

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: sysCardCol.implicitHeight + 18; radius: 12
                color: Qt.rgba(1, 1, 1, 0.045); border.width: 1; border.color: Qt.rgba(0.83, 0.69, 0.22, 0.22)
                ColumnLayout {
                    id: sysCardCol; anchors.fill: parent; anchors.margins: 9; spacing: 4
                    InfoRow { k: "Release"; v: hud.sysInfo.os || "Vyom OS 3.1"; valColor: "#E8BC6C" }
                    InfoRow { k: "Kernel"; v: hud.sysInfo.kernel || "—" }
                    InfoRow { k: "Host"; v: hud.sysInfo.host || "vyom-os" }
                    InfoRow { k: "Uptime"; v: hud.sysInfo.uptime || "—"; valColor: "#5EDA9A" }
                    InfoRow { k: "Profile"; v: hud.sysInfo.mode || "Standard"; valColor: "#D2C2FF" }
                }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: 6
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Health Check"; onClicked: { hud.expanded = false; hud.runCmd("konsole --hold -e /usr/bin/vyom-doctor") } }
                PlasmaComponents.Button { Layout.fillWidth: true; text: "Self-Heal";    onClicked: { hud.expanded = false; hud.runCmd("konsole --hold -e /usr/bin/vyom-doctor --heal") } }
            }
        }
    }
}
