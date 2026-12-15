import QtQuick
import QtQuick.Controls

Button {
    id: root
    property string glyph: ""
    property string hint: ""
    property bool selected: false
    property string tone: "regular"
    property int size: 37
    property int textSize: 13
    readonly property bool primary: tone === "primary"
    readonly property color foreground: primary ? "white" : tone === "danger" ? Tone.danger
        : tone === "accent" || selected ? Tone.accentInk : Tone.mutedStrong
    property bool animatePress: true
    implicitHeight: size
    implicitWidth: text.length ? Math.max(size, content.implicitWidth + leftPadding + rightPadding) : size
    leftPadding: text.length ? 11 : 0
    rightPadding: leftPadding
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true
    scale: animatePress && down ? 0.955 : 1
    opacity: enabled ? 1 : 0.60
    Accessible.name: hint.length ? hint : text
    ToolTip.visible: hovered && hint.length > 0
    ToolTip.text: hint
    ToolTip.delay: 650
    Behavior on scale { SpringAnimation { spring: 4.6; damping: 0.43; epsilon: 0.003 } }

    background: Glass {
        material: root.primary ? "primary" : root.tone === "accent" || root.selected ? "accent" : "control"
        lit: root.hovered || root.down || root.visualFocus
        opacity: root.tone === "tab" && !root.visualFocus ? 0 : root.tone === "plain" && !lit && !root.selected ? 0 : 1
        border.color: root.visualFocus ? Tone.accent : root.primary ? Tone.tint(4, .73, .49) : Tone.rim
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }

    contentItem: Item {
        implicitWidth: content.implicitWidth
        implicitHeight: content.implicitHeight
        Row {
            id: content
            anchors.centerIn: parent
            spacing: 6
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.glyph.length > 0
                glyph: root.glyph
                width: root.size < 34 ? 15 : 17
                height: width
                color: root.foreground
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.text.length > 0
                text: root.text
                color: root.foreground
                font.family: Tone.font
                font.pixelSize: root.textSize
                font.weight: root.primary || root.selected || root.tone === "accent" ? Font.DemiBold : Font.Medium
            }
        }
    }
}
