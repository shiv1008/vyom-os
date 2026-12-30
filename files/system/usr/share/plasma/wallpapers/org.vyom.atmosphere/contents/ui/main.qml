import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    property bool liveRain: true
    property real mistPhase: 0.0
    property real sunPhase: 0.0

    Image {
        id: forestImg
        anchors.fill: parent
        source: "file:///usr/share/vyom-atmosphere/wallpapers/atmosphere-forest.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
    }

    // Subtle breathing warm dawn sunbeam wash (upper-right)
    Rectangle {
        anchors.fill: parent
        opacity: 0.08 + 0.04 * Math.sin(root.sunPhase)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.55; color: "transparent" }
            GradientStop { position: 1.0; color: "#F6D79A" }
        }
    }

    // Lightweight animated rain streaks + drifting valley mist
    Canvas {
        id: rainCanvas
        anchors.fill: parent
        visible: root.liveRain
        property var drops: []

        Component.onCompleted: {
            var arr = []
            for (var i = 0; i < 68; i++) {
                arr.push({
                    x: Math.random(),
                    y: Math.random(),
                    len: 0.025 + Math.random() * 0.045,
                    spd: 0.014 + Math.random() * 0.016,
                    alpha: 0.08 + Math.random() * 0.14
                })
            }
            drops = arr
        }

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            // Soft drifting mist ribbon across mid valley
            var my = height * 0.56
            var mxShift = Math.sin(root.mistPhase) * width * 0.06
            var grad = ctx.createRadialGradient(width * 0.52 + mxShift, my, 10, width * 0.52 + mxShift, my, width * 0.44)
            grad.addColorStop(0.0, "rgba(232, 224, 200, 0.10)")
            grad.addColorStop(0.6, "rgba(186, 194, 182, 0.04)")
            grad.addColorStop(1.0, "rgba(186, 194, 182, 0.0)")
            ctx.fillStyle = grad
            ctx.fillRect(0, height * 0.25, width, height * 0.55)

            // Gentle diagonal rain streaks
            ctx.lineWidth = 1.0
            for (var i = 0; i < drops.length; i++) {
                var d = drops[i]
                var x1 = d.x * width
                var y1 = d.y * height
                var l = d.len * height
                ctx.strokeStyle = d.x > 0.62
                    ? "rgba(248, 226, 180, " + d.alpha.toFixed(3) + ")"
                    : "rgba(218, 228, 232, " + d.alpha.toFixed(3) + ")"
                ctx.beginPath()
                ctx.moveTo(x1, y1)
                ctx.lineTo(x1 - l * 0.08, y1 + l)
                ctx.stroke()
            }
        }
    }

    Timer {
        interval: 66  // ~15 FPS — ultra-low GPU overhead even inside VirtualBox
        running: root.liveRain
        repeat: true
        onTriggered: {
            root.mistPhase += 0.014
            root.sunPhase += 0.018
            var arr = rainCanvas.drops
            for (var i = 0; i < arr.length; i++) {
                arr[i].y += arr[i].spd
                arr[i].x -= arr[i].spd * 0.07
                if (arr[i].y > 1.08) {
                    arr[i].y = -0.06
                    arr[i].x = Math.random() * 1.12
                }
            }
            rainCanvas.requestPaint()
        }
    }
}
