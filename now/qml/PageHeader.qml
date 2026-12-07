import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string title: ""
    property bool compact: false
    property Component trailing: null
    spacing: 10

    ColumnLayout {
        Layout.fillWidth: false
        spacing: root.compact ? 2 : 4
        RowLayout {
            spacing: 6
            Icon { glyph: "calendar"; Layout.preferredWidth: 14; Layout.preferredHeight: 14 }
            Text {
                text: now.dateLabel
                color: Tone.mutedStrong
                font.family: Tone.font
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
        Text {
            text: root.title
            color: Tone.ink
            font.family: Tone.font
            font.pixelSize: root.compact ? 31 : 47
            font.weight: Font.DemiBold
            font.letterSpacing: root.compact ? -1 : -2.5
        }
    }

    Item { Layout.fillWidth: true }

    Loader {
        sourceComponent: root.trailing
        visible: status === Loader.Ready
        Layout.alignment: Qt.AlignBottom
    }
}
