import QtQuick
import QtQuick.Layouts

Item {
    id: root
    required property var host
    readonly property bool narrow: width < 730

    function append() {
        if (taskInput.text.trim().length && now.addTask(taskInput.text, false))
            taskInput.clear()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 13
        PageHeader {
            Layout.fillWidth: true
            title: "每日计划"
            compact: root.narrow || root.height < 640
            trailing: Component {
                Pill { text: "回到今天"; size: 33; onClicked: now.selectToday() }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: root.narrow ? 1 : 2
            rowSpacing: 12
            columnSpacing: 13

            Glass {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 595
                Layout.preferredHeight: 310

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: root.narrow ? 12 : 17
                    spacing: 11

                    RowLayout {
                        Layout.fillWidth: true
                        SectionTitle { glyph: root.narrow ? "" : "list"; text: now.planLabel }
                        Item { Layout.fillWidth: true }
                        Pill { glyph: "back"; size: 29; hint: "前一天"; onClicked: now.moveDay(-1) }
                        Pill { text: now.planDate; size: 29; textSize: 11; hint: "选择日期"; onClicked: root.host.openDate() }
                        Pill { glyph: "next"; size: 29; hint: "后一天"; onClicked: now.moveDay(1) }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Field {
                            id: taskInput
                            objectName: "planTask"
                            Layout.fillWidth: true
                            placeholderText: "打算做什么？"
                            onAccepted: root.append()
                        }
                        Pill { text: "添加任务"; tone: "accent"; onClicked: root.append() }
                    }

                    TaskList {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        editable: true
                        tasks: now.planTasks
                        onFocusTask: function(taskId, title) {
                            if (now.active)
                                root.host.showToast("请先结束当前这轮专注。")
                            else if (now.selectTask(taskId, title))
                                root.host.go(0)
                        }
                        onEditTask: function(taskId, title) { root.host.openEdit(taskId, title) }
                        onRemoveTask: function(taskId, title) {
                            root.host.confirm("删除这项任务？", title, "删除", function() { now.deleteTask(taskId) })
                        }
                    }
                }
            }

            Glass {
                visible: !root.narrow || root.height > 595
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 435
                Layout.preferredHeight: 275

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: root.narrow ? 12 : 17
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        SectionTitle { glyph: "calendar"; text: now.monthLabel }
                        Item { Layout.fillWidth: true }
                        Pill { glyph: "back"; size: 29; hint: "上个月"; onClicked: now.moveMonth(-1) }
                        Pill { glyph: "next"; size: 29; hint: "下个月"; onClicked: now.moveMonth(1) }
                    }
                    GridLayout {
                        id: calendarGrid
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.maximumHeight: 346
                        columns: 7
                        columnSpacing: 3
                        rowSpacing: 3

                        Repeater {
                            model: ["一", "二", "三", "四", "五", "六", "日"]
                            delegate: Text {
                                required property string modelData
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.preferredHeight: 19
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: modelData
                                color: Tone.muted
                                font.family: Tone.font
                                font.pixelSize: 11
                            }
                        }
                        Repeater {
                            model: now.calendarDays
                            delegate: Pill {
                                id: day
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.preferredWidth: 1
                                Layout.preferredHeight: 27
                                Layout.maximumHeight: 44
                                tone: modelData.today && !modelData.selected ? "regular" : "plain"
                                selected: modelData.selected
                                text: modelData.label
                                size: 21
                                textSize: 12
                                leftPadding: 0
                                opacity: modelData.inMonth ? 1 : .47
                                Accessible.name: modelData.key
                                onClicked: now.selectDate(modelData.key)

                                Rectangle {
                                    visible: day.modelData.hasTask
                                    width: 4
                                    height: width
                                    radius: 2
                                    color: Tone.accentDeep
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 2
                                }
                            }
                        }
                    }

                    Text {
                        visible: !root.narrow
                        text: "圆点表示已安排任务"
                        color: Tone.muted
                        font.family: Tone.font
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
