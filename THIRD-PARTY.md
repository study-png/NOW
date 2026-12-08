# Windows 便携包的第三方组件

NOW 以 [GNU GPL v3](LICENSE) 发布。便携包保留独立的 Qt 动态库和插件，可在 `NOW/_internal/PyQt6/Qt6` 中替换对应组件。包内的 `licenses` 目录提供许可和版权声明。

## v0.1.0 构建与对应源码

NOW 的源码和构建脚本随 [v0.1.0](https://github.com/study-png/NOW/releases/tag/v0.1.0) 提供。应用与运行库来自 [Windows 构建记录](https://github.com/study-png/NOW/actions/runs/47987661743)；发行包补充了许可证和本说明。

| 组件 | 便携包版本 | 对应源码与说明 |
| --- | --- | --- |
| PyQt6 | 6.10.2 | [PyQt6 源码发行包](https://pypi.org/project/PyQt6/6.10.2/#files)，GNU GPL v3 |
| PyQt6-sip | 13.13.1 | [PyQt6-sip 源码发行包](https://pypi.org/project/PyQt6-sip/13.13.1/#files) |
| Qt（PyQt6-Qt6） | 6.10.2 | [Qt 对应源码](https://download.qt.io/archive/qt/6.10/6.10.2/single/)、[模块许可](https://doc.qt.io/qt-6.10/licensing.html)、[第三方组件和版权声明](https://doc.qt.io/qt-6.10/licenses-used-in-qt.html) |
| CPython | 3.12.10 | [Python 对应源码](https://www.python.org/downloads/release/python-31210/)、[Python 及所附组件声明](https://docs.python.org/release/3.12.10/license.html) |
| Pillow | 12.3.0 | [Pillow 源码发行包](https://pypi.org/project/Pillow/12.3.0/#files)、[Windows wheel 构建脚本和依赖](https://github.com/python-pillow/Pillow/tree/12.3.0/winbuild) |
| PyInstaller | 6.22.3 | [PyInstaller 源码发行包](https://pypi.org/project/pyinstaller/6.22.3/#files)、[许可及引导程序例外](https://pyinstaller.org/en/stable/license.html) |
| Microsoft Visual C++ 运行库 | 随构建环境和 Qt 一并部署 | [Microsoft 运行库说明](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) |
