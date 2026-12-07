import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property bool compact: false
    spacing: root.compact ? 6 : 12

    Repeater {
        model: now.metrics
        delegate: Glass {
            id: card
            required property var modelData
            radius: root.compact ? 15 : 18
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: root.compact ? 47 : 59

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: root.compact ? 8 : 13
                anchors.rightMargin: 7
                spacing: 8

                Glass {
                    visible: !root.compact
                    material: "accent"
                    radius: 10
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    Icon { anchors.centerIn: parent; glyph: card.modelData.icon; width: 16; height: 16 }
                }
                ColumnLayout {
                    spacing: 1
                    Layout.fillWidth: true
                    Text {
                        text: card.modelData.label
                        color: Tone.muted
                        font.family: Tone.font
                        font.pixelSize: 11
                    }
                    Text {
                        Layout.fillWidth: true
                        text: card.modelData.value
                        color: Tone.ink
                        font.family: Tone.font
                        font.pixelSize: root.compact ? 14 : 19
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
