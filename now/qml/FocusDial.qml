import QtQuick

Item {
    id: root
    property bool quiet: false
    property real displayedProgress: now.progress
    readonly property bool longTime: now.countdown.length > 5
    readonly property int digitSize: Math.max(20, Math.round(width * (longTime ? .218 : .278)))
    readonly property color blue: Tone.accentDeep
    Behavior on displayedProgress {
        enabled: root.visible
        NumberAnimation { duration: 340; easing.type: Easing.OutCubic }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -4
        radius: width / 2
        color: Tone.dark ? "#18296593" : "#4cffffff"
        border.width: 1
        border.color: Tone.rim
    }
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        border.color: Tone.rim
        gradient: Gradient {
            GradientStop { position: 0; color: Tone.dark ? "#243e60" : "#fcffffff" }
            GradientStop { position: .58; color: Tone.dark ? "#142942" : "#ecf9fcff" }
            GradientStop { position: 1; color: Tone.tint(1, .64, Tone.dark ? .16 : .9, .88) }
        }
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        radius: width / 2
        color: "transparent"
        border.color: Tone.dark ? "#183792cf" : "#89ffffff"
    }
    Canvas {
        id: ring
        anchors.fill: parent
        onVisibleChanged: if (visible) requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Connections {
            target: root
            function onDisplayedProgressChanged() { if (ring.visible) ring.requestPaint() }
            function onBlueChanged() { ring.requestPaint() }
        }
        onPaint: {
            const c = getContext("2d")
            const mid = width / 2, radius = Math.max(0, mid - Math.max(7, width * .037))
            c.clearRect(0, 0, width, height)
            if (width >= 164 && !root.quiet) {
                c.strokeStyle = Tone.tint(0, .69, Tone.dark ? .78 : .44, .44)
                c.lineWidth = 1
                c.beginPath()
                for (let i = 0; i < 60; i++) {
                    const angle = i * Math.PI / 30
                    const x = Math.sin(angle), y = Math.cos(angle)
                    const outer = radius - width * .034
                    const inner = outer - (i % 5 === 0 ? width * .029 : width * .012)
                    c.moveTo(mid + outer * x, mid + outer * y)
                    c.lineTo(mid + inner * x, mid + inner * y)
                }
                c.stroke()
            }
            c.lineWidth = Math.max(2.7, width / 64)
            c.lineCap = "round"
            c.strokeStyle = Tone.tint(2, .45, .66, .33)
            c.beginPath()
            c.arc(mid, mid, radius, 0, Math.PI * 2)
            c.stroke()
            if (root.displayedProgress > 0) {
                const color = c.createLinearGradient(0, height, width, 0)
                color.addColorStop(0, Tone.accentDeep)
                color.addColorStop(1, Tone.sky)
                c.strokeStyle = color
                c.beginPath()
                c.arc(mid, mid, radius, -Math.PI / 2, -Math.PI / 2 + root.displayedProgress * Math.PI * 2)
                c.stroke()
                const angle = root.displayedProgress * Math.PI * 2
                const x = mid + radius * Math.sin(angle)
                const y = mid - radius * Math.cos(angle)
                c.beginPath()
                c.arc(x, y, Math.max(3.2, width * .021), 0, Math.PI * 2)
                c.fillStyle = "white"
                c.fill()
                c.lineWidth = Math.max(1.6, width / 110)
                c.strokeStyle = Tone.accent
                c.stroke()
            }
        }
    }
    Column {
        anchors.centerIn: parent
        width: parent.width * 0.84
        spacing: Math.max(4, root.width / 48)
        Text {
            width: parent.width
            visible: root.width > 100 && !(root.quiet && now.status === "running")
            text: now.statusLabel
            color: Tone.accentInk
            horizontalAlignment: Text.AlignHCenter
            font.family: Tone.font
            font.pixelSize: Math.min(13, Math.max(10, root.width / 18))
            font.weight: Font.Medium
        }
        Text {
            objectName: "countdownDisplay"
            width: parent.width
            text: now.countdown
            horizontalAlignment: Text.AlignHCenter
            color: Tone.ink
            font.family: Tone.numberFont
            font.pixelSize: root.digitSize
            font.weight: Font.DemiBold
            font.letterSpacing: -root.digitSize * .061
            Accessible.name: "倒计时 " + text
        }
        Text {
            width: parent.width
            visible: root.quiet && now.active && now.taskTitle.length > 0 && root.width > 130
            textFormat: Text.PlainText
            text: now.taskTitle
            color: Tone.mutedStrong
            horizontalAlignment: Text.AlignHCenter
            font.family: Tone.font
            font.pixelSize: 13
            elide: Text.ElideRight
        }
    }
}
