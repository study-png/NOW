pragma Singleton
import QtQuick

QtObject {
    readonly property real hue: now.hue
    readonly property bool dark: now.settings.dark
    readonly property real primaryLightness: {
        const color = tint(0, .86, .5)
        const luminance = .2126 * color.r + .7152 * color.g + .0722 * color.b
        return Math.min(.49, .206 / Math.max(.1, luminance))
    }
    readonly property color ink: dark ? "#f0f6ff" : "#132c4c"
    readonly property color muted: dark ? "#a9bdd4" : "#536a85"
    readonly property color mutedStrong: dark ? "#c4d6ed" : "#385372"
    readonly property color line: dark ? "#454f739c" : "#24567b9f"
    readonly property color rim: dark ? "#456e99c8" : "#f0ffffff"
    readonly property color accent: tint(0, .80, dark ? .70 : .49)
    readonly property color accentInk: tint(5, .69, dark ? .82 : .32)
    readonly property color accentDeep: tint(6, .81, dark ? .62 : .45)
    readonly property color sky: tint(-18, .90, dark ? .75 : .60)
    readonly property color mist: tint(0, .67, dark ? .36 : .87)
    readonly property color danger: dark ? "#ffa2ad" : "#a32a42"
    readonly property string font: now.uiFont
    readonly property string numberFont: now.numberFont

    function tint(offset, saturation, lightness, alpha) {
        let h = (((hue + offset) % 360) + 360) % 360 / 360
        return Qt.hsla(h, saturation, lightness, alpha === undefined ? 1 : alpha)
    }
}
