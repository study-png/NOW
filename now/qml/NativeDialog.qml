import QtQuick
import QtQuick.Controls

Dialog {
    id: root
    property string heading: ""
    modal: true
    padding: 16
    closePolicy: Popup.CloseOnEscape
    parent: Overlay.overlay
    width: Math.min(parent ? parent.width - 28 : 404, 414)
    x: parent ? (parent.width - width) / 2 : 0
    y: parent ? Math.max(7, (parent.height - height) / 2) : 7

    header: Item {
        implicitHeight: 48
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 7
            text: root.heading
            color: Tone.ink
            font.family: Tone.font
            font.pixelSize: 18
            font.weight: Font.DemiBold
        }
        Pill {
            anchors.right: parent.right
            anchors.rightMargin: 11
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 3
            glyph: "close"
            hint: "关闭"
            size: 29
            onClicked: root.close()
        }
    }

    background: Glass {
        material: "dialog"
        radius: 24
        border.color: Tone.rim
    }

    Overlay.modal: Rectangle { color: Tone.dark ? "#80050812" : "#49325374" }
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 170 }
        NumberAnimation { property: "scale"; from: .955; to: 1; duration: 250; easing.type: Easing.OutBack }
    }
    exit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 125 } }
}
