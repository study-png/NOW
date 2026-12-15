# NOW

**No Other World · 把这一刻，留给眼前的事。**

读完一章，想通一道题，写下迟迟没有落笔的第一行。日子里许多值得做的事，都从这样一段安静的时间开始。

NOW 是一款为学习、阅读和写作设计的桌面专注工具。名字取自 *No Other World*，可意译为「忘我」，也可读作「当下」。当倒计时开始，近处是手里的事，远处是你想抵达的地方。

[下载 Windows x64 便携版](https://github.com/study-png/NOW/releases/latest/download/NOW-Windows-x64.zip) · [Linux 运行指南](#在-linux-运行) · [版本记录](https://github.com/study-png/NOW/releases)

**初次使用**　Windows 10（1809 或更新）和 Windows 11 的 x64 电脑可直接使用便携版。解压整个 ZIP，打开 `NOW` 文件夹，双击 `NOW.exe` 即可，无需安装 Python。

**从旧版更新**　等这一轮专注结束，退出 NOW，再将新版解压到新文件夹。在同一台电脑、同一个 Windows 账户下打开新版，已有的计划、记录和目标会自动读入。

## 一眼看见今天

![浅色专注首页，左侧为带刻度的倒计时，右侧是今日清单，底部是日、周、月统计](docs/images/focus.webp)

*以下截图均来自 NOW 桌面应用，使用演示数据。*

早晨坐到桌前，先选出今天想做的第一件事。点「今日计划」里任务旁的播放按钮，任务名就会填入计时框。临时有了别的想法，也可以直接写下来。

选 **15、25、45 或 60 分钟**，或者自定分钟和秒数，点「开始专注」。如果只想安静读一会儿，把任务名留空也好。

## 计时开始，界面安静下来

![深色沉浸界面，环形进度指示还剩 17 分 42 秒，中央显示本轮任务，下方是长期目标](docs/images/immersive.webp)

进入沉浸界面后，圆环随着剩余时间慢慢收拢。想看一眼清单，按 `Esc` 或点「返回」，计时会继续。

中途离开可以暂停，提前做完可以点「结束并记录」。NOW 只累计实际专注的时长。从计划带入的任务，在这一轮结束后可以点**「勾选完成」**。如果一本书还没读完，就让它留在清单里，等下一轮再续。

### 把时间放到屏幕一角

<img src="docs/images/floating.png" alt="半透明悬浮倒计时和长期目标" width="178">

看网课、查资料或写文章时，点「悬浮计时」，把数字拖到顺眼的位置。它会浮在其他窗口上方，双击就能回到主窗口。

右键点击数字，可以暂停、继续，或从 **35%、50%、65%、80%、100%** 五档中选择不透明度。NOW 会记住你的选择。断开外接屏幕后，悬浮窗会移回可见区域。

## 每日计划，留一点余地

![每日计划页，左侧可勾选、编辑或带入任务，右侧月历用圆点标出有安排的日期](docs/images/planner.webp)

给一件事选个日子，至于几点做，留给那一天决定。月历上有圆点的日子已有安排，点日期即可查看清单。翻得远了，点「回到今天」就好。

每项任务都能改名、勾选、删除，或带到专注页。即使两项计划同名，结束时也只会勾选当初选中的那一项。

## 回望每一段认真

![专注统计页，顶部汇总今日、本周和本月时长，下方展示周趋势与逐条记录](docs/images/statistics.webp)

**统计页**汇总今日、本周和本月的专注时长。切换周图、月图就能翻看往期。鼠标移到柱形上可以查看当天时长，点击可筛选当日记录，再点一次回到整个周期。也可以用 `Tab` 移动焦点，按回车或空格选择日期。

每条记录都保留了任务名、结束时间和专注时长。跨过午夜的一轮，时长会分别计入两天。误开了计时，确认删除那条记录，图表和总时长会一起更新。

**删错了也能找回。** 删除计划或专注记录后，可在底部提示出现的 8 秒内点「撤销」，恢复刚删掉的内容。

## 从晨光到夜读

![深色外观下的专注首页，深蓝底色与浅蓝表盘](docs/images/night.webp)

白天是清透的白蓝，夜里可以在右上角的「设置」中打开**深色外观**。按钮、表盘和图表会一同换色。打开「跟随桌面壁纸」，NOW 会在后台提取壁纸的颜色，无法取色时沿用默认配色。

<img src="docs/images/settings.webp" alt="设置中的长期目标、深色外观、壁纸取色、提示音和桌面通知" width="480">

在「长期目标」里，写下你想慢慢做到的事。这行字会随你走过专注、计划、统计、沉浸和悬浮界面。结束提示音与桌面通知可分别开关，图书馆里也能安静使用。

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
