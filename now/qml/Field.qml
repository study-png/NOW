import QtQuick
import QtQuick.Controls

TextField {
    id: root
    implicitHeight: 39
    selectByMouse: true
    color: Tone.ink
    placeholderTextColor: Tone.muted
    selectionColor: Tone.mist
    selectedTextColor: Tone.ink
    font.family: Tone.font
    font.pixelSize: 13
    leftPadding: 13
    rightPadding: 13
    maximumLength: 180
    Accessible.name: placeholderText
    background: Glass {
        material: "control"
        lit: root.activeFocus
        border.color: root.activeFocus ? Tone.accent : "#e8ffffff"
    }
}
