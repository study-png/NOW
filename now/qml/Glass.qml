import QtQuick

Rectangle {
    id: root
    property string material: "panel"
    property bool lit: false
    readonly property bool panel: material === "panel"
    readonly property bool solid: material === "dialog"
    readonly property bool primary: material === "primary"
    readonly property bool accent: material === "accent"
    property real brightness: lit ? .045 : 0
    Behavior on brightness { NumberAnimation { duration: 160 } }
    radius: panel ? 26 : height / 2
    border.color: primary ? Tone.tint(0, .78, .62, .88) : Tone.rim
    border.width: 1
    gradient: Gradient {
        GradientStop {
            position: 0
            color: root.primary ? Tone.tint(-6, .91, Tone.primaryLightness + .04 + root.brightness)
                : root.solid ? (Tone.dark ? "#273b55" : "#fcfeff")
                : root.accent ? Tone.tint(-9, .84, Tone.dark ? .33 : .95, .98)
                : Tone.dark ? Tone.tint(1, .41, .235 + root.brightness, .91) : "#faffffff"
        }
        GradientStop {
            position: 1
            color: root.primary ? Tone.tint(6, .79, Tone.primaryLightness - .065 + root.brightness)
                : root.solid ? (Tone.dark ? "#17283e" : "#edf5ff")
                : root.accent ? Tone.tint(1, .81, Tone.dark ? .24 : .845, .96)
                : Tone.dark ? Tone.tint(3, .43, .155 + root.brightness, .9)
                : Tone.tint(-3, .79, .95 + root.brightness, root.panel ? .76 : .85)
        }
    }

    Rectangle {
        z: -1
        x: 2
        y: root.panel ? 5 : 3
        width: Math.max(0, root.width - 4)
        height: root.height
        radius: root.radius
        color: Tone.dark ? "#29020b19" : Tone.tint(4, .52, .43, root.primary ? .17 : .08)
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, root.radius - 1)
        color: "transparent"
        border.color: root.primary ? "#46ffffff" : Tone.dark ? "#0fffffff" : "#195686af"
    }
}
