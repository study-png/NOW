import QtQuick

Canvas {
    id: root
    property bool quiet: false
    property color tint: Tone.tint(0, .77, .81)
    readonly property bool dark: Tone.dark
    onDarkChanged: requestPaint()
    onTintChanged: requestPaint()
    onQuietChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const c = getContext("2d")
        const w = width, h = height
        c.globalAlpha = 1
        c.clearRect(0, 0, w, h)

        const base = c.createLinearGradient(0, 0, w, h)
        base.addColorStop(0, Tone.tint(-15, .69, dark ? .135 : .92))
        base.addColorStop(0.47, Tone.tint(5, .61, dark ? .095 : .966))
        base.addColorStop(1, Tone.tint(0, .77, dark ? .18 : quiet ? .93 : .855))
        c.fillStyle = base
        c.fillRect(0, 0, w, h)

        const glow = c.createRadialGradient(w * .12, h * .16, 0, w * .12, h * .16, w * .61)
        glow.addColorStop(0, Tone.tint(-21, .94, dark ? .45 : .81, quiet ? .08 : dark ? .16 : .38))
        glow.addColorStop(1, Qt.rgba(0, 0, 0, 0))
        c.fillStyle = glow
        c.fillRect(0, 0, w, h)
        c.globalAlpha = dark ? .13 : .83
        const glint = c.createLinearGradient(w * .35, h * .39, w * .72, h)
        glint.addColorStop(0, Qt.rgba(1, 1, 1, quiet ? .29 : .49))
        glint.addColorStop(0.37, Tone.tint(-10, .6, .96, quiet ? .16 : .42))
        glint.addColorStop(1, Tone.tint(5, .74, .80, quiet ? .13 : .38))
        c.beginPath()
        c.moveTo(-w * .04, h * .80)
        c.bezierCurveTo(w * .24, h * .45, w * .64, h * .17, w * 1.07, h * .37)
        c.lineTo(w * 1.08, h * 1.08)
        c.lineTo(0, h * 1.08)
        c.closePath()
        c.fillStyle = glint
        c.fill()

        c.beginPath()
        c.moveTo(w * .22, h * 1.14)
        c.bezierCurveTo(w * .48, h * .74, w * .79, h * .64, w * 1.07, h * .57)
        c.lineTo(w * 1.09, h * 1.02)
        c.lineTo(w * .22, h * 1.14)
        const lower = c.createLinearGradient(w * .65, h * .61, w * .73, h)
        lower.addColorStop(0, Qt.rgba(1, 1, 1, quiet ? .23 : .43))
        lower.addColorStop(1, Qt.rgba(1, 1, 1, .02))
        c.fillStyle = lower
        c.fill()
    }
}
