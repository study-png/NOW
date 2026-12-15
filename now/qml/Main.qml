import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    objectName: "mainWindow"
    width: 1160
    height: 765
    minimumWidth: 344
    minimumHeight: 455
    visible: true
    color: Tone.dark ? "#102036" : "#edf5fa"
    title: (now.status === "running" ? now.countdown + " · " : "") + Qt.application.displayName
    property int page: 0
    property bool immersive: false
    readonly property bool narrow: width < 710
    readonly property bool compact: height < 650
    readonly property int edge: Math.min(48, Math.max(12, Math.round(width * .038)))
    property var confirmCallback: null
    property string editing: ""

    function go(index) {
        immersive = false
        page = index
    }
    function showToast(message, undo = false) {
        undoButton.visible = undo
        toastTimer.interval = undo ? 8000 : 3100
        toastLabel.text = message
        toastBox.visible = true
        toastTimer.restart()
    }
    function confirm(title, detail, actionText, callback) {
        confirmDialog.heading = title
        confirmDetail.text = detail
        confirmButton.text = actionText
        confirmCallback = callback
        confirmDialog.open()
    }
    function openDuration() {
        minutes.text = String(Math.floor(now.duration / 60))
        seconds.text = String(now.duration % 60)
        durationDialog.open()
        minutes.forceActiveFocus()
        minutes.selectAll()
    }
    function openDate() {
        dateInput.text = now.planDate
        dateDialog.open()
        dateInput.forceActiveFocus()
        dateInput.selectAll()
    }
    function openEdit(taskId, name) {
        editing = taskId
        editInput.text = name
        editDialog.open()
        editInput.forceActiveFocus()
        editInput.selectAll()
    }
    function openSettings() {
        goalInput.text = now.goal
        settingsDialog.open()
    }

    onClosing: function(close) {
        close.accepted = false
        if (focusPage.flushDraft())
            now.closeMain()
    }
    onPageChanged: pageAnimation.restart()
    onImmersiveChanged: {
        if (immersive)
            quietAnimation.restart()
    }
    Component.onCompleted: immersive = now.active

    Connections {
        target: now
        function onUndoAvailable(message) { root.showToast(message, true) }
        function onToast(message) { root.showToast(message) }
        function onFocusEntered() { root.immersive = true }
    }

    Shortcut {
        sequence: "Esc"
        enabled: root.immersive && !settingsDialog.visible && !durationDialog.visible && !confirmDialog.visible
        onActivated: root.immersive = false
    }
    Atmosphere { anchors.fill: parent; quiet: root.immersive }

    Item {
        id: dashboard
        visible: !root.immersive
        width: Math.min(parent.width, 1250)
        height: parent.height
        anchors.horizontalCenter: parent.horizontalCenter
        property int inset: root.edge

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: dashboard.inset
            anchors.rightMargin: dashboard.inset
            anchors.topMargin: root.compact ? 10 : 16
            anchors.bottomMargin: root.compact ? 10 : 20
            spacing: root.compact ? 7 : 11

            RowLayout {
                Layout.fillWidth: true
                Layout.minimumHeight: root.narrow ? 39 : 46
                Layout.maximumHeight: Layout.minimumHeight
                spacing: root.narrow ? 3 : 8

                Item {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 80
                    Layout.minimumWidth: root.narrow ? 58 : 80
                    Layout.fillHeight: true
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: root.narrow ? 4 : 7
                        Image {
                            width: root.narrow ? 27 : 34
                            height: width
                            source: appIcon
                            sourceSize.width: 96
                            sourceSize.height: 96
                            smooth: true
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "NOW"
                            color: Tone.ink
                            font.family: Tone.numberFont
                            font.pixelSize: root.narrow ? 17 : 22
                            font.weight: Font.Bold
                            font.letterSpacing: -1
                        }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.go(0) }
                }

                Glass {
                    material: "control"
                    Layout.preferredWidth: tabs.implicitWidth + 8
                    Layout.preferredHeight: tabs.implicitHeight + 8
                    Glass {
                        material: "accent"
                        x: 4 + root.page * (width + tabs.spacing)
                        y: 4
                        width: (tabs.width - 2 * tabs.spacing) / 3
                        height: tabs.height
                        Behavior on x {
                            NumberAnimation { duration: 285; easing.type: Easing.OutBack; easing.overshoot: .78 }
                        }
                    }
                    Row {
                        id: tabs
                        anchors.centerIn: parent
                        spacing: 3
                        Repeater {
                            model: [{name: "专注", icon: "timer"}, {name: "计划", icon: "list"}, {name: "统计", icon: "chart"}]
                            delegate: Pill {
                                required property var modelData
                                required property int index
                                objectName: "nav_" + index
                                text: modelData.name
                                glyph: root.narrow ? "" : modelData.icon
                                size: root.narrow ? 32 : 37
                                textSize: root.narrow ? 12 : 13
                                leftPadding: root.narrow ? 8 : 13
                                tone: "tab"
                                selected: index === root.page
                                onClicked: root.go(index)
                            }
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 80
                    Layout.minimumWidth: root.narrow ? 58 : 80
                    Layout.fillHeight: true
                    Pill {
                        id: settingsButton
                        objectName: "settingsButton"
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        glyph: "settings"
                        hint: "设置与长期目标"
                        size: root.narrow ? 33 : 42
                        onClicked: root.openSettings()
                    }
                }
            }

            GoalStrip {
                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: parent.width
                limit: Math.round(Math.min(580, dashboard.width - 2 * dashboard.inset))
            }

            StackLayout {
                id: pages
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 600
                currentIndex: root.page
                transform: Translate { id: pageOffset; y: 0 }

                FocusPage { id: focusPage; host: root }
                PlanPage { host: root }
                StatsPage { host: root }
            }
        }
    }

    ParallelAnimation {
        id: pageAnimation
        NumberAnimation { target: pages; property: "opacity"; from: .42; to: 1; duration: 260; easing.type: Easing.OutCubic }
        NumberAnimation { target: pageOffset; property: "y"; from: 8; to: 0; duration: 315; easing.type: Easing.OutBack }
    }

    Item {
        id: quietPage
        visible: root.immersive
        anchors.fill: parent

        RowLayout {
            anchors.fill: parent
            anchors.margins: root.edge
            anchors.topMargin: root.compact ? 11 : 20
            anchors.bottomMargin: 0
            Pill { text: "返回"; glyph: "back"; Layout.alignment: Qt.AlignTop; size: 34; hint: "返回专注首页（Esc）"; onClicked: root.immersive = false }
            Item { Layout.fillWidth: true }
            Pill { objectName: "floatingButton"; visible: now.active; text: "悬浮计时"; glyph: "overlay"; Layout.alignment: Qt.AlignTop; size: 34; onClicked: now.floatTimer() }
        }

        ColumnLayout {
            id: quietContent
            anchors.fill: parent
            anchors.topMargin: root.compact ? 58 : 75
            anchors.bottomMargin: root.compact ? 23 : 46
            anchors.leftMargin: root.edge
            anchors.rightMargin: root.edge
            spacing: root.compact ? 8 : 13

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                FocusDial {
                    anchors.centerIn: parent
                    width: Math.max(0, Math.min(parent.width - 12, parent.height - 12, 420))
                    height: width
                    quiet: true
                }
            }

            GoalStrip {
                objectName: "quietGoal"
                bordered: false
                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: quietContent.width
                limit: Math.round(Math.min(520, quietContent.width))
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 9
                Pill {
                    objectName: "completePlan"
                    visible: now.canCompleteTask
                    text: "勾选完成"
                    glyph: "check"
                    size: root.compact ? 40 : 46
                    onClicked: now.completeTask()
                }
                Pill {
                    objectName: "quietTimerAction"
                    size: root.compact ? 43 : 53
                    glyph: now.status === "running" ? "pause" : "play"
                    tone: "primary"
                    hint: now.status === "running" ? "暂停计时" : now.status === "paused" ? "继续专注" : "开始专注"
                    onClicked: now.toggleTimer(focusPage.taskField.text)
                }
                Pill {
                    objectName: "quietFinish"
                    visible: now.active
                    size: root.compact ? 43 : 53
                    glyph: "stop"
                    hint: "结束并记录"
                    onClicked: now.finishTimer()
                }
            }
        }
    }

    ParallelAnimation {
        id: quietAnimation
        NumberAnimation { target: quietContent; property: "opacity"; from: .40; to: 1; duration: 290; easing.type: Easing.OutCubic }
        NumberAnimation { target: quietContent; property: "scale"; from: .963; to: 1; duration: 360; easing.type: Easing.OutBack }
    }

    NativeDialog {
        id: settingsDialog
        heading: "设置"

        contentItem: ColumnLayout {
            spacing: 10

            Text { text: "长期目标"; color: Tone.ink; font.family: Tone.font; font.pixelSize: 14; font.weight: Font.DemiBold }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Field {
                    id: goalInput
                    objectName: "goalInput"
                    Layout.fillWidth: true
                    maximumLength: 140
                    placeholderText: "写下你想长期坚持的事"
                    onAccepted: saveGoal.clicked()
                }
                Pill {
                    id: saveGoal
                    objectName: "saveGoal"
                    text: "保存目标"
                    tone: "primary"
                    onClicked: {
                        if (now.setGoal(goalInput.text)) {
                            goalInput.text = now.goal
                            settingsDialog.close()
                            root.showToast(now.goal.length ? "长期目标已保存。" : "长期目标已清空。")
                        }
                    }
                }
            }

            Repeater {
                model: [
                    {key: "dark", label: "深色外观"},
                    {key: "wallpaper", label: "跟随桌面壁纸"},
                    {key: "sound", label: "结束提示音"},
                    {key: "notification", label: "桌面通知"}
                ]
                delegate: Item {
                    id: setting
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 39
                    ColumnLayout {
                        anchors.left: parent.left
                        anchors.right: toggle.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            text: setting.modelData.label
                            color: Tone.ink
                            font.family: Tone.font
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                        Text {
                            visible: setting.modelData.key === "wallpaper"
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: now.wallpaperStatus
                            color: Tone.muted
                            font.family: Tone.font
                            font.pixelSize: 11
                        }
                    }
                    Switch {
                        id: toggle
                        objectName: "setting_" + setting.modelData.key
                        checked: now.settings[setting.modelData.key]
                        leftPadding: 0
                        rightPadding: 0
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: 43
                        implicitHeight: 26
                        Accessible.name: setting.modelData.label
                        onClicked: {
                            if (!now.setSetting(setting.modelData.key, checked))
                                checked = now.settings[setting.modelData.key]
                        }
                        indicator: Rectangle {
                            width: 41
                            height: 23
                            radius: 12
                            color: toggle.checked ? Tone.accentDeep : Tone.dark ? "#445e78" : "#9cb3cb"
                            anchors.centerIn: parent
                            Rectangle {
                                x: toggle.checked ? 20 : 3
                                y: 3
                                width: 17
                                height: 17
                                radius: 9
                                color: "#f8fcff"
                                Behavior on x { SpringAnimation { spring: 4; damping: .54; epsilon: .05 } }
                            }
                        }
                        contentItem: Item {}
                    }
                }
            }

            Rectangle { height: 1; Layout.fillWidth: true; color: "#2c527897" }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "No Other World"
                color: Tone.mutedStrong
                font.family: Tone.numberFont
                font.pixelSize: 12
                font.letterSpacing: .9
            }
        }
    }

    NativeDialog {
        id: durationDialog
        heading: "自定义时长"
        contentItem: ColumnLayout {
            spacing: 11
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { text: "分钟"; color: Tone.mutedStrong; font.family: Tone.font; font.pixelSize: 13 }
                    Field {
                        id: minutes
                        objectName: "customMinutes"
                        Layout.fillWidth: true
                        maximumLength: 3
                        validator: IntValidator { bottom: 0; top: 999 }
                        inputMethodHints: Qt.ImhDigitsOnly
                        onAccepted: customSave.clicked()
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { text: "秒"; color: Tone.mutedStrong; font.family: Tone.font; font.pixelSize: 13 }
                    Field {
                        id: seconds
                        objectName: "customSeconds"
                        Layout.fillWidth: true
                        maximumLength: 2
                        validator: IntValidator { bottom: 0; top: 59 }
                        inputMethodHints: Qt.ImhDigitsOnly
                        onAccepted: customSave.clicked()
                    }
                }
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                Pill { text: "取消"; onClicked: durationDialog.close() }
                Pill {
                    id: customSave
                    objectName: "saveCustomDuration"
                    text: "设定时长"
                    tone: "primary"
                    onClicked: {
                        const mins = Number(minutes.text), secs = Number(seconds.text)
                        if (mins > 999 || secs > 59 || !mins && !secs)
                            root.showToast("请输入 1 秒至 999 分 59 秒的时长。")
                        else if (now.setDuration(mins * 60 + secs))
                            durationDialog.close()
                    }
                }
            }
        }
    }

    NativeDialog {
        id: dateDialog
        heading: "选择日期"
        contentItem: ColumnLayout {
            spacing: 10
            Field {
                id: dateInput
                Layout.fillWidth: true
                maximumLength: 10
                placeholderText: "YYYY-MM-DD"
                onAccepted: dateSave.clicked()
            }
            Pill {
                id: dateSave
                Layout.alignment: Qt.AlignRight
                text: "确定"
                tone: "accent"
                onClicked: { if (now.selectDate(dateInput.text)) dateDialog.close() }
            }
        }
    }

    NativeDialog {
        id: editDialog
        heading: "编辑任务"
        contentItem: ColumnLayout {
            spacing: 10
            Field {
                id: editInput
                Layout.fillWidth: true
                placeholderText: "任务名称"
                onAccepted: editSave.clicked()
            }
            Pill {
                id: editSave
                Layout.alignment: Qt.AlignRight
                text: "保存任务"
                tone: "accent"
                onClicked: { if (now.editTask(root.editing, editInput.text)) editDialog.close() }
            }
        }
    }

    NativeDialog {
        id: confirmDialog
        onClosed: root.confirmCallback = null
        contentItem: ColumnLayout {
            spacing: 12
            Text {
                id: confirmDetail
                textFormat: Text.PlainText
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Tone.mutedStrong
                font.family: Tone.font
                font.pixelSize: 13
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                Pill { objectName: "cancelConfirmation"; text: "取消"; onClicked: confirmDialog.close() }
                Pill {
                    id: confirmButton
                    objectName: "confirmAction"
                    tone: "danger"
                    onClicked: {
                        const callback = root.confirmCallback
                        confirmDialog.close()
                        if (callback)
                            callback()
                    }
                }
            }
        }
    }

    Glass {
        id: toastBox
        parent: Overlay.overlay
        visible: false
        z: 100
        material: "dialog"
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(root.width - 18, toastLabel.implicitWidth + (undoButton.visible ? 102 : 34))
        height: undoButton.visible ? 46 : 38
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: undoButton.visible ? 7 : 16
            Text {
                id: toastLabel
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font.family: Tone.font
                font.pixelSize: 13
                color: Tone.ink
            }
            Pill {
                id: undoButton
                objectName: "undoDeletion"
                text: "撤销"
                tone: "accent"
                size: 32
                onClicked: now.undoDelete()
            }
        }
        Timer { id: toastTimer; onTriggered: toastBox.visible = false }
    }
}
