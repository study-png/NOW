pragma Singleton
import QtQuick

QtObject {
    readonly property real hue: now.hue
    readonly property color ink: "#172740"
    readonly property color muted: "#586b84"
    readonly property color mutedStrong: "#435975"
    readonly property color line: "#294b72"
    readonly property color accent: tint(0, 0.73, 0.52)
    readonly property color accentInk: tint(8, 0.52, 0.31)
    readonly property color accentDeep: tint(6, 0.74, 0.43)
    readonly property color sky: tint(-16, 0.76, 0.65)
    readonly property color mist: tint(0, 0.78, 0.89)
    readonly property string font: now.uiFont
    readonly property string numberFont: now.numberFont

    function tint(offset, saturation, lightness, alpha) {
        let h = (((hue + offset) % 360) + 360) % 360 / 360
        return Qt.hsla(h, saturation, lightness, alpha === undefined ? 1 : alpha)
    }
}
