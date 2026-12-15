import QtQuick
import QtQuick.Controls

Item {
    id: root
    property bool bordered: true
    property int limit: 420
    visible: now.goal.length > 0
    implicitWidth: Math.min(limit, label.implicitWidth + icon.width + 32)
    implicitHeight: bordered ? 30 : 22

    Glass {
        anchors.fill: parent
        material: "control"
        visible: root.bordered
    }
    Icon {
        id: icon
        glyph: "target"
        width: 14
        height: width
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: root.bordered ? 11 : 4
    }
    Text {
        id: label
        textFormat: Text.PlainText
        text: now.goal
        color: Tone.mutedStrong
        font.family: Tone.font
        font.pixelSize: root.bordered ? 12 : 13
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: icon.right
        anchors.leftMargin: 7
        anchors.right: parent.right
        anchors.rightMargin: root.bordered ? 10 : 4
        elide: Text.ElideRight
    }
    HoverHandler { id: hover }
    ToolTip.visible: hover.hovered && label.truncated
    ToolTip.text: "<span>" + now.goal.replace(/&/g, "&amp;").replace(/</g, "&lt;") + "</span>"
    Accessible.name: "长期目标 " + now.goal
}
