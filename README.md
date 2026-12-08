# NOW

**No Other World · 把这一刻，留给眼前的事。**

读完一章，想通一道题，写下迟迟没有落笔的第一行。日子里许多值得做的事，都从这样一段安静的时间开始。

NOW 是一款为学习、阅读和写作设计的桌面专注工具。名字取自 *No Other World*，可意译为「忘我」，也可读作「当下」。当倒计时开始，近处是手里的事，远处是你想抵达的地方。

**Windows** 可直接下载便携版。解压后双击 `NOW` 文件夹里的 `NOW.exe`，保留整个文件夹即可，无需安装 Python。支持 Windows 10（1809 或更新）和 Windows 11 的 x64 版本。 [下载 Windows x64 版](https://github.com/study-png/NOW/releases/latest/download/NOW-Windows-x64.zip)

**Linux** 可从源码启动。 [查看 Linux 运行方法](#在-linux-运行)

## 一眼看见今天

![NOW 专注首页，左侧是倒计时与时长预设，右侧是今日清单与完成进度](docs/images/focus.webp)

*界面截图使用演示数据。*

**专注首页**把当前日期、时间、倒计时与今日计划摆在同一屏。选 **15、25、45、60 分钟**的预设，或按分钟和秒自由设定时长。在输入框写下这一轮要做的事，也可以从计划页把任务带入计时。今日清单能随手添加、勾选，下面还有一句简短的寄语。

计时随时可以暂停和继续。倒计时归零会自动留下记录，提前收束时也可点「结束并记录」。统计只累计实际专注的时间。

## 计时开始，界面安静下来

![NOW 沉浸专注界面，中央是大字倒计时，下方显示长期目标和计时控制](docs/images/immersive.webp)

开始计时后，NOW 自动进入**沉浸界面**。计划和统计退到背景，只留下倒计时、当前任务、已设置的长期目标和必要的控制。按 `Esc` 或点「返回」可回到主界面，计时继续。

需要一边查资料、一边看时间时，点右上角的**悬浮计时**。半透明数字会浮在其他窗口之上，可以拖到屏幕一角。设置过的长期目标会显示在数字下方，双击数字回到主窗口。

<img src="docs/images/floating.png" alt="NOW 透明悬浮倒计时，数字下方显示一行长期目标" width="180">

## 每日计划，留一点余地

![NOW 每日计划页，左边可以勾选和编辑任务，右边是标注待办日期的月历](docs/images/planner.webp)

**计划页**用月历串起每日清单。把事情放在某一天即可，具体何时完成，由当天的节奏决定。月历上的蓝点表示这天有安排，点日期即可查看清单，点「回到今天」就能回到当日。

任务可以新增、改名、删除，做完一件便勾掉一件。想立即动手，点任务旁的播放按钮，把它带入专注页。

## 回望每一段认真

![NOW 专注统计页，顶部汇总今日、本周和本月时长，下方展示趋势和逐条记录](docs/images/statistics.webp)

**统计页**汇总今日、本周和本月的实际专注时长。周图、月图可翻看往期，点图中的某一天，就能查看当天的时长和相关记录。跨过午夜的一次专注，会把时长分到实际发生的两天。

每条记录都带有任务名称、结束时间和专注时长。误开了计时，可点对应记录旁的删除按钮。确认后，相关数字和图表会一并更新。

## 设置适合自己的节奏

![NOW 设置窗口，含长期目标输入框和壁纸取色、提示音、桌面通知开关](docs/images/settings.webp)

**长期目标**在设置里写下。保存后，它会出现在专注、计划、统计、沉浸和悬浮界面里，提醒自己这一小段时间通向哪里。

界面以白蓝为底，按钮和对话框使用半透明的玻璃质感，页面切换带有轻微的回弹。窗口会随尺寸调整布局。开启「跟随桌面壁纸」后，会尝试提取当前壁纸的颜色，取色不可用时沿用白蓝主题。「结束提示音」和「桌面通知」可分别开关。

## 数据留在本机

NOW 是基于 Qt Quick 的原生桌面应用。界面、计时和数据存储都在同一个应用进程里运行。计划、专注记录、长期目标和设置保存在各自的电脑上。

| 平台 | 默认数据文件 |
| --- | --- |
| Linux | `~/.local/share/now-focus/focus.json`，遵循 `XDG_DATA_HOME` |
| Windows | `%LOCALAPPDATA%\NOW\focus.json` |

Linux 首次启动时若找到旧版「时隅」的本机数据，会导入已保存的计划、专注记录和基础设置。切换前可以等旧版这轮计时结算。

## 在 Linux 运行

在 Debian / Ubuntu 系列发行版上，从源码目录运行以下命令。

```sh
sudo apt install python3-pyqt6 python3-pyqt6.qtqml python3-pyqt6.qtquick python3-pil \
  qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts \
  qml6-module-qtquick-shapes qml6-module-qtquick-window qml6-module-qtquick-templates \
  qml6-module-qtqml-workerscript
./run.sh
```

运行 `./install-desktop.py` 可把 NOW 加入当前用户的应用菜单。KDE 壁纸取色读取本机缓存。提示音和通知可分别通过 `paplay` 和 `notify-send` 提供。

## 在 Windows 从源码运行与打包

需要 Python 3.12 x64。在仓库根目录执行以下 PowerShell 命令。

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m now.app
```

用以下命令生成 `dist\NOW\NOW.exe`。分享时保留整个 `dist\NOW` 文件夹。

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-build.txt
.\.venv\Scripts\python.exe scripts\build_windows.py
```

Windows 使用系统提示音，通过系统托盘发送桌面通知。通知是否弹出取决于 Windows 的通知设置。

开发或测试时，可给任一平台的启动命令加 `--data-dir`，指定独立的数据目录。此模式关闭提示音和系统通知，并跳过旧版数据导入。

## 开源许可

NOW 以 GNU GPL v3 发布。 [许可证](LICENSE) · [Windows 便携包的第三方组件与对应源码](THIRD-PARTY.md)
