import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string glyph: ""
    property string text: ""
    spacing: 8

    Glass {
        visible: root.glyph.length > 0
        material: "accent"
        radius: 11
        Layout.preferredWidth: 33
        Layout.preferredHeight: 33
        Icon { anchors.centerIn: parent; glyph: root.glyph; width: 17; height: 17 }
    }
    Text {
        text: root.text
        color: Tone.ink
        font.family: Tone.font
        font.pixelSize: 17
        font.weight: Font.DemiBold
    }
}
