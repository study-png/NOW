import QtQuick
import QtQuick.Layouts

Item {
    id: root
    required property var host
    readonly property bool narrow: width < 704
    readonly property bool dense: height < 600
    property alias taskField: taskField

    function flushDraft() {
        if (now.active || !taskField.dirty)
            return true
        draft.stop()
        if (!now.setDraft(taskField.text))
            return false
        taskField.dirty = false
        return true
    }

    function submitQuickTask() {
        if (quickTask.text.trim().length > 0 && now.addTask(quickTask.text, true))
            quickTask.clear()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: root.dense ? 9 : 13

        PageHeader {
            Layout.fillWidth: true
            title: "专注时刻"
            compact: root.dense || root.narrow
            trailing: Component {
                Glass {
                    material: "control"
                    width: root.narrow ? 76 : 119
                    height: 45
                    Icon { glyph: "clock"; visible: !root.narrow; x: 13; anchors.verticalCenter: parent.verticalCenter; width: 22; height: width }
                    Column {
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: root.narrow ? 0 : 14
                        spacing: 0
                        Text { text: "当前时间"; color: Tone.muted; font.family: Tone.font; font.pixelSize: 10 }
                        Text { text: now.clock; color: Tone.ink; font.family: Tone.numberFont; font.pixelSize: 21; font.weight: Font.DemiBold }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 13

            Glass {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 560

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: root.narrow ? 12 : 17
                    spacing: root.dense ? 6 : 8

                    RowLayout {
                        Layout.fillWidth: true
                        SectionTitle { glyph: "timer"; text: "专注计时" }
                        Item { Layout.fillWidth: true }
                        Pill { visible: now.active; glyph: "overlay"; hint: "悬浮计时"; size: 33; onClicked: now.floatTimer() }
                        Pill { glyph: "expand"; hint: "进入沉浸专注"; size: 33; onClicked: root.host.immersive = true }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 52
                        FocusDial {
                            anchors.centerIn: parent
                            width: Math.max(0, Math.min(parent.width - 18, parent.height - 10, root.dense ? 247 : 306))
                            height: width
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: root.narrow ? 4 : 6
                        Repeater {
                            model: [15, 25, 45, 60]
                            delegate: Pill {
                                required property int modelData
                                objectName: "preset_" + modelData
                                text: modelData + " 分钟"
                                size: root.dense ? 28 : 30
                                textSize: 12
                                leftPadding: root.narrow ? 5 : 10
                                selected: now.duration === modelData * 60
                                enabled: !now.active
                                onClicked: now.setDuration(modelData * 60)
                            }
                        }
                        Pill {
                            objectName: "customDuration"
                            text: "自定义"
                            glyph: root.narrow ? "" : "tune"
                            size: root.dense ? 28 : 30
                            textSize: 12
                            leftPadding: root.narrow ? 8 : 10
                            selected: [900, 1500, 2700, 3600].indexOf(now.duration) < 0
                            enabled: !now.active
                            onClicked: root.host.openDuration()
                        }
                    }

                    Field {
                        id: taskField
                        objectName: "focusTask"
                        Layout.fillWidth: true
                        Layout.maximumWidth: 430
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: root.dense ? 34 : 39
                        placeholderText: "这一段时间，打算专注做什么？"
                        readOnly: now.active
                        Component.onCompleted: text = now.taskTitle
                        property bool dirty: false
                        onTextEdited: {
                            dirty = true
                            draft.restart()
                        }
                        onAccepted: {
                            draft.stop()
                            now.toggleTimer(text)
                        }
                        Timer {
                            id: draft
                            interval: 500
                            onTriggered: root.flushDraft()
                        }
                        Connections {
                            target: now
                            function onTaskSelected(title) {
                                draft.stop()
                                taskField.dirty = false
                                taskField.text = title
                            }
                            function onUpdated() {
                                if (now.active)
                                    taskField.dirty = false
                                if (!taskField.dirty && !taskField.inputMethodComposing
                                        && (!taskField.activeFocus || now.active)
                                        && taskField.text !== now.taskTitle)
                                    taskField.text = now.taskTitle
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.maximumWidth: 430
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        Pill {
                            objectName: "timerAction"
                            Layout.fillWidth: true
                            size: root.dense ? 34 : 39
                            glyph: now.status === "running" ? "pause" : "play"
                            tone: "primary"
                            textSize: 14
                            text: now.status === "running" ? "暂停计时" : now.status === "paused" ? "继续专注" : "开始专注"
                            onClicked: {
                                draft.stop()
                                now.toggleTimer(taskField.text)
                            }
                        }
                        Pill { visible: now.active; size: root.dense ? 34 : 39; glyph: "stop"; hint: "结束并记录"; onClicked: now.finishTimer() }
                        Pill {
                            size: root.dense ? 34 : 39; glyph: "reset"; hint: "重置倒计时"
                            onClicked: {
                                if (now.active)
                                    root.host.confirm("重置本轮计时？", "本轮已经过去的时间将不计入统计。", "重置", function() { now.resetTimer() })
                                else
                                    now.resetTimer()
                            }
                        }
                    }
                }
            }

            Glass {
                visible: !root.narrow
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 350

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 17
                    spacing: 9

                    RowLayout {
                        Layout.fillWidth: true
                        SectionTitle { glyph: "list"; text: "今日计划" }
                        Item { Layout.fillWidth: true }
                        Pill {
                            text: "查看计划"; glyph: "next"; size: 29; textSize: 12
                            onClicked: { now.selectToday(); root.host.go(1) }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "已完成 " + now.todayDone + " / " + now.todayTasks.length
                            color: Tone.muted
                            font.family: Tone.font
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                        Text {
                            text: (now.todayTasks.length ? Math.round(now.todayDone / now.todayTasks.length * 100) : 0) + "%"
                            color: Tone.accentInk
                            font.family: Tone.numberFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 5
                        radius: 4
                        color: Tone.tint(0, .55, .65, .23)
                        Rectangle {
                            height: parent.height
                            width: now.todayTasks.length ? parent.width * now.todayDone / now.todayTasks.length : 0
                            radius: 4
                            color: Tone.accent
                            Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                        }
                    }

                    TaskList {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        tasks: now.todayTasks
                        onFocusTask: function(taskId, title) {
                            if (now.selectTask(taskId, title))
                                taskField.forceActiveFocus()
                        }
                        emptyTitle: "今天还没有任务"
                        emptyHint: "写下一件想做的事。"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Field {
                            id: quickTask
                            objectName: "quickTask"
                            Layout.fillWidth: true
                            placeholderText: "添加一项今日任务"
                            onAccepted: root.submitQuickTask()
                        }
                        Pill { glyph: "up"; hint: "保存今日任务"; tone: "accent"; onClicked: root.submitQuickTask() }
                    }
                    RowLayout {
                        visible: !root.dense
                        Layout.fillWidth: true
                        spacing: 6
                        Icon { glyph: "sparkle"; Layout.preferredWidth: 14; Layout.preferredHeight: 14 }
                        Text { text: now.quote; color: Tone.mutedStrong; font.family: Tone.font; font.pixelSize: 12 }
                    }
                }
            }
        }

        Pill {
            visible: root.narrow && root.height > 420
            Layout.fillWidth: true
            size: 31
            glyph: "list"
            text: "今日计划   ·   已完成 " + now.todayDone + " / " + now.todayTasks.length
            onClicked: { now.selectToday(); root.host.go(1) }
        }

        Metrics {
            visible: root.height > 385
            Layout.fillWidth: true
            compact: root.dense || root.narrow
        }
    }
}
