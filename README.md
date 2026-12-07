# NOW

**No Other World**

别无他界 / 唯此一境

中文意译是 **忘我** 或 **当下**。把最日常的 *NOW* 拆成 *No Other World*。开始学习后，外界的纷扰退到背景里，只剩眼前这一件事。

NOW 是一个基于 Qt Quick 的 Linux 桌面专注工具。计时、界面、计划与本机存储在同一应用进程内运行。

## 功能

- 支持 15、25、45、60 分钟预设，以及分钟和秒级自定义倒计时。暂停和提前结束可保留本轮实际专注时长。
- 按日期安排、编辑和勾选每日计划，记录每轮专注，汇总每日、每周和每月时长。跨午夜的专注按实际发生日期计入统计。误计时可在「统计」页逐条删除，相关统计随之更新。
- 沉浸倒计时和可拖动、可置顶的透明悬浮窗。双击悬浮数字返回主窗口。
- 在设置中填写长期目标，专注、计划、统计、沉浸和悬浮视图均可显示。
- 白蓝玻璃主题、弹性控件动效、可选的壁纸取色、结束提示音和桌面通知。

## 在 Linux 运行

需要 Python 3、PyQt6、Qt Quick / Qt Quick Controls / Qt Quick Layouts / Qt Quick Shapes 和 Pillow。以下为 Debian / Ubuntu 系列的软件包名称。

```sh
sudo apt install python3-pyqt6 python3-pyqt6.qtqml python3-pyqt6.qtquick python3-pil \
  qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts \
  qml6-module-qtquick-shapes qml6-module-qtquick-window qml6-module-qtquick-templates \
  qml6-module-qtqml-workerscript
./run.sh
```

用 `./install-desktop.py` 把 NOW 加入当前用户的应用菜单。KDE 环境中的壁纸取色读取本机缓存，提示音与通知分别使用 `paplay` 和 `notify-send`（可选）。

## 本机数据与旧版导入

默认数据文件是 `~/.local/share/now-focus/focus.json`，也遵循 `XDG_DATA_HOME`。首次正常启动时，若找到时隅的本机数据，NOW 会复制已有计划、已经结算的专注记录和基础设置，然后写入自己的数据目录。正在进行的倒计时由开启它的旧版继续处理。准备切换时，可等旧版这轮计时结束后再首次打开 NOW。

开发或测试使用 `./run.sh --data-dir /绝对路径/now-test`。测试数据独立保存，自动关闭提示音和系统通知，也不会触发旧版导入。

目前实现 Linux 桌面版，数据只保存在本机。
