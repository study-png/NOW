import QtQuick

Rectangle {
    id: root
    property string material: "panel"
    property bool lit: false
    radius: material === "panel" ? 25 : height / 2
    color: "transparent"
    border.width: 1
    border.color: "#e8ffffff"
    gradient: Gradient {
        GradientStop { position: 0; color: root.material === "accent" ? "#f6ffffff"
                : root.lit ? "#f4ffffff" : root.material === "panel" ? "#cfffffff" : "#b7ffffff" }
        GradientStop { position: 0.52; color: root.material === "accent" ? Tone.tint(0, .80, .88, .77)
                : root.material === "panel" ? "#57ffffff" : root.lit ? "#d0ffffff" : "#55ffffff" }
        GradientStop { position: 1; color: root.material === "accent" ? Tone.tint(2, .62, .82, .76)
                : root.material === "panel" ? "#b0f4faff" : "#a9edf6fd" }
    }

    Rectangle {
        z: -1
        x: 2
        y: root.material === "panel" ? 4 : 3
        width: Math.max(0, root.width - 4)
        height: root.height
        radius: Math.max(0, root.radius - 1)
        color: Tone.tint(4, .38, .49, root.material === "panel" ? .072 : .105)
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, root.radius - 1)
        color: "transparent"
        border.width: 1
        border.color: root.material === "panel" ? "#327ca5c9" : "#407ca5c9"
        opacity: 0.45
    }
}
