import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property var tasks: []
    property bool editable: false
    property string emptyTitle: "这一天还没有安排"
    property string emptyHint: "添加任务，按自己的节奏完成。"
    signal focusTask(string taskId, string title)
    signal editTask(string taskId, string title)
    signal removeTask(string taskId, string title)

    Column {
        anchors.centerIn: parent
        visible: !root.tasks.length && root.height > 38
        spacing: 5

        Glass {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.height > 78
            material: "accent"
            width: 33
            height: width
            radius: 11
            Icon { anchors.centerIn: parent; glyph: "list"; width: 16; height: 16 }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.emptyTitle
            color: Tone.mutedStrong
            font.family: Tone.font
            font.pixelSize: 14
            font.weight: Font.Medium
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.height > 77
            text: root.emptyHint
            color: Tone.muted
            font.family: Tone.font
            font.pixelSize: 12
        }
    }

    ListView {
        id: list
        anchors.fill: parent
        visible: count > 0
        model: root.tasks
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            width: list.width
            height: Math.max(44, taskText.implicitHeight + 17)

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                visible: row.index + 1 < list.count
                color: Tone.line
            }
            RowLayout {
                anchors.fill: parent
                anchors.rightMargin: 6
                spacing: 6

                CheckBox {
                    objectName: "taskCheck_" + row.index
                    Layout.fillWidth: true
                    text: row.modelData.name
                    checked: row.modelData.done
                    hoverEnabled: true
                    spacing: 8
                    padding: 2
                    onClicked: {
                        if (!now.toggleTask(row.modelData.id, checked))
                            checked = row.modelData.done
                    }
                    indicator: Glass {
                        x: 2
                        y: Math.round((parent.height - height) / 2)
                        width: 18
                        height: width
                        material: parent.checked ? "accent" : "control"
                        border.color: parent.activeFocus ? Tone.accent : "#758198b2"
                        Icon { anchors.centerIn: parent; glyph: "check"; visible: parent.parent.checked; width: 14; height: 14 }
                    }
                    contentItem: Text {
                        id: taskText
                        leftPadding: 27
                        textFormat: Text.PlainText
                        text: parent.text
                        color: parent.checked ? Tone.muted : Tone.ink
                        font.family: Tone.font
                        font.pixelSize: 14
                        font.strikeout: parent.checked
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                }
                Pill {
                    objectName: "focusPlan_" + row.index
                    visible: root.editable || (!now.active && !row.modelData.done)
                    size: 29
                    glyph: "play"
                    hint: "带入专注计时"
                    tone: "plain"
                    onClicked: root.focusTask(row.modelData.id, row.modelData.name)
                }
                Pill {
                    visible: root.editable
                    size: 27
                    glyph: "edit"
                    hint: "编辑任务"
                    tone: "plain"
                    onClicked: root.editTask(row.modelData.id, row.modelData.name)
                }
                Pill {
                    visible: root.editable
                    size: 27
                    glyph: "trash"
                    hint: "删除任务"
                    tone: "plain"
                    onClicked: root.removeTask(row.modelData.id, row.modelData.name)
                }
            }
        }
    }
}
