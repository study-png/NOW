import QtQuick

Item {
    id: root
    property bool quiet: false
    property real displayedProgress: now.progress
    readonly property bool longTime: now.countdown.length > 5
    readonly property int digitSize: Math.max(20, Math.round(width * (longTime ? .25 : .316)))
    readonly property color blue: Tone.accentDeep
    Behavior on displayedProgress { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -4
        radius: width / 2
        color: "#34ffffff"
        border.width: 1
        border.color: "#dcffffff"
    }
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        border.color: "#ecffffff"
        gradient: Gradient {
            GradientStop { position: 0; color: "#ecffffff" }
            GradientStop { position: .58; color: "#b7f6fbff" }
            GradientStop { position: 1; color: Tone.tint(1, .71, .88, .72) }
        }
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        radius: width / 2
        color: "transparent"
        border.color: "#89ffffff"
    }
    Canvas {
        id: ring
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Connections {
            target: root
            function onDisplayedProgressChanged() { ring.requestPaint() }
            function onBlueChanged() { ring.requestPaint() }
        }
        onPaint: {
            const c = getContext("2d")
            const mid = width / 2, radius = Math.max(0, mid - Math.max(7, width * .037))
            c.clearRect(0, 0, width, height)
            c.lineWidth = Math.max(2.4, width / 94)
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
            text: now.taskTitle
            color: Tone.mutedStrong
            horizontalAlignment: Text.AlignHCenter
            font.family: Tone.font
            font.pixelSize: 13
            elide: Text.ElideRight
        }
    }
}
