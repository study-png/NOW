# NOW

**No Other World**

别无他界 / 唯此一境

中文意译是 **忘我** 或 **当下**。把最日常的 *NOW* 拆成 *No Other World*。开始学习后，外界的纷扰退到背景里，只剩眼前这一件事。

NOW 是一个基于 Qt Quick 的桌面专注工具，支持 Linux 和 Windows。计时、界面、计划与本机存储在同一应用进程内运行。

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

默认数据文件在 Windows 上是 `%LOCALAPPDATA%\NOW\focus.json`。在 Linux 上是 `~/.local/share/now-focus/focus.json`，也遵循 `XDG_DATA_HOME`。Linux 首次启动若找到时隅的本机数据，NOW 会导入已保存的计划、专注记录和基础设置。准备切换时，可等旧版这轮计时结算后再首次打开 NOW。

开发或测试时可给启动命令加 `--data-dir` 指定独立数据目录。测试模式会关闭提示音和系统通知，并跳过旧版导入。

## 在 Windows 运行和开发

Windows 10（1809 或更新）和 Windows 11 的 x64 版本可使用便携包。下载 [NOW-Windows-x64.zip](https://github.com/study-png/NOW/releases/latest/download/NOW-Windows-x64.zip)，解压后在完整的 `NOW` 文件夹里双击 `NOW.exe`。无需安装 Python。

从源码运行需要 Python 3.12 x64。在仓库根目录执行以下 PowerShell 命令。

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m now.app
```

修改源码后，可用以下命令重新生成 `dist\NOW\NOW.exe`。分享时请保留整个 `dist\NOW` 文件夹。

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-build.txt
.\.venv\Scripts\python.exe scripts\build_windows.py
```

Windows 结束提示音使用系统音，桌面通知通过系统托盘显示，是否弹出取决于 Windows 的通知设置。开启「跟随桌面壁纸」后，NOW 会尝试从 Windows 返回的壁纸文件取色。Windows 和 Linux 均把数据保存在各自本机。

## 开源许可

NOW 以 [GNU GPL v3](LICENSE) 发布。Windows 便携包的依赖版本、许可和对应源码入口见 [第三方组件说明](THIRD-PARTY.md)。
