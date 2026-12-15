import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    required property var host
    readonly property bool narrow: width < 712

    ColumnLayout {
        anchors.fill: parent
        spacing: root.narrow || root.height < 475 ? 8 : 12

        PageHeader {
            Layout.fillWidth: true
            title: "专注统计"
            compact: root.narrow || root.height < 635
        }

        Metrics { Layout.fillWidth: true; compact: root.narrow || root.height < 640 }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: root.narrow ? 1 : 2
            columnSpacing: 13
            rowSpacing: 9

            Glass {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 590
                Layout.preferredHeight: 260

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: root.narrow ? 10 : 17
                    spacing: root.narrow ? 4 : 9

                    RowLayout {
                        Layout.fillWidth: true
                        SectionTitle { glyph: root.narrow ? "" : "chart"; text: "专注趋势" }
                        Item { Layout.fillWidth: true }
                        Pill { text: "本周"; size: 28; selected: now.statsRange === "week"; onClicked: now.selectRange("week") }
                        Pill { text: "本月"; size: 28; selected: now.statsRange === "month"; onClicked: now.selectRange("month") }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: now.rangeLabel
                            color: Tone.muted
                            font.family: Tone.font
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                        Pill { glyph: "back"; size: 27; hint: "上一周期"; onClicked: now.movePeriod(-1) }
                        Pill { glyph: "next"; size: 27; hint: "下一周期"; enabled: now.hasNextPeriod; onClicked: now.movePeriod(1) }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.maximumHeight: 265
                        Repeater {
                            model: 4
                            Rectangle {
                                required property int index
                                x: 0
                                y: Math.max(0, (parent.height - 16) * index / 3)
                                width: parent.width
                                height: 1
                                color: Tone.line
                            }
                        }

                        RowLayout {
                            anchors.fill: parent
                            spacing: root.narrow ? 1 : 4
                            Repeater {
                                model: now.chart
                                delegate: Item {
                                    id: cell
                                    required property var modelData
                                    Layout.fillHeight: true
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1

                                    activeFocusOnTab: true
                                    Accessible.role: Accessible.Button
                                    Accessible.name: modelData.detail
                                    Accessible.onPressAction: now.selectChartDay(modelData.key)
                                    Keys.onReturnPressed: now.selectChartDay(modelData.key)
                                    Keys.onSpacePressed: now.selectChartDay(modelData.key)
                                    ToolTip.visible: hover.hovered || activeFocus
                                    ToolTip.text: modelData.detail
                                    ToolTip.delay: 150
                                    HoverHandler { id: hover }
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 8
                                        color: Tone.tint(0, .79, .57, .12)
                                        opacity: hover.hovered || cell.activeFocus || cell.modelData.selected ? 1 : 0
                                        Behavior on opacity { NumberAnimation { duration: 120 } }
                                    }
                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: dayLabel.top
                                        width: Math.max(2, Math.min(29, parent.width * .64))
                                        height: Math.max(3, (parent.height - 16) * cell.modelData.fill)
                                        radius: Math.min(5, width / 2)
                                        opacity: cell.modelData.fill === 0 ? .24 : cell.modelData.selected || hover.hovered ? 1 : .77
                                        gradient: Gradient {
                                            GradientStop { position: 0; color: Tone.sky }
                                            GradientStop { position: 1; color: Tone.accentDeep }
                                        }
                                    }
                                    Text {
                                        id: dayLabel
                                        anchors.bottom: parent.bottom
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        height: 16
                                        text: cell.modelData.label
                                        color: Tone.muted
                                        font.family: Tone.font
                                        font.pixelSize: 10
                                    }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: now.selectChartDay(cell.modelData.key) }
                                }
                            }
                        }
                    }

                    Text {
                        text: now.chartCaption
                        color: Tone.mutedStrong
                        font.family: Tone.font
                        font.pixelSize: 12
                    }
                }
            }

            Glass {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 420
                Layout.preferredHeight: 160

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: root.narrow ? 10 : 17
                    spacing: 7

                    RowLayout {
                        Layout.fillWidth: true
                        SectionTitle { glyph: root.narrow ? "" : "clock"; text: "专注记录" }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: records.count + " 次"
                            color: Tone.accentInk
                            font.family: Tone.font
                            font.pixelSize: 12
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Text {
                            anchors.centerIn: parent
                            visible: !records.count && parent.height > 18
                            text: "这一时段还没有专注记录"
                            color: Tone.muted
                            font.family: Tone.font
                            font.pixelSize: 12
                        }
                        ListView {
                            id: records
                            objectName: "historyList"
                            anchors.fill: parent
                            clip: true
                            model: now.history
                            boundsBehavior: Flickable.StopAtBounds
                            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                            delegate: Item {
                                id: historyRow
                                required property var modelData
                                required property int index
                                width: records.width
                                height: 43
                                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tone.line; visible: historyRow.index + 1 < records.count }
                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 6
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text { text: historyRow.modelData.task; textFormat: Text.PlainText; color: Tone.ink; font.family: Tone.font; font.pixelSize: 13; font.weight: Font.Medium; Layout.fillWidth: true; elide: Text.ElideRight }
                                        Text { text: historyRow.modelData.when; color: Tone.muted; font.family: Tone.font; font.pixelSize: 11 }
                                    }
                                    Text { text: historyRow.modelData.duration; color: Tone.accentInk; font.family: Tone.font; font.pixelSize: 12; font.weight: Font.DemiBold }
                                    Pill {
                                        objectName: "deleteRecord_" + historyRow.modelData.id
                                        glyph: "trash"
                                        hint: "删除这条专注记录"
                                        size: 30
                                        tone: "plain"
                                        onClicked: {
                                            const recordId = historyRow.modelData.id
                                            root.host.confirm("删除这条专注记录？", historyRow.modelData.deleteDetail, "删除", function() {
                                                now.deleteRecord(recordId)
                                            })
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
