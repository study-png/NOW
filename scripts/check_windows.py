"""Smoke-test the real Windows Qt backend, persisted data and overlay."""
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

from PyQt6 import sip
from PyQt6.QtCore import Qt, QUrl
from PyQt6.QtQml import QQmlApplicationEngine
from PyQt6.QtQuick import QQuickWindow
from PyQt6.QtTest import QTest
from PyQt6.QtWidgets import QApplication

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from now.app import Desktop, ICON, QML, locations
from now.bridge import Bridge
from now.store import Store
from now.wallpaper import WallpaperColor


def main():
    if sys.platform != "win32":
        raise SystemExit("Run on Windows with the native Qt platform.")
    os.environ.setdefault("QT_QUICK_CONTROLS_STYLE", "Basic")
    app = QApplication(["now-windows-check"])
    app.setQuitOnLastWindowClosed(False)
    assert app.platformName() == "windows"
    default_data, legacy = locations()
    assert default_data.name == "NOW" and legacy is None

    with TemporaryDirectory(prefix="NOW 状态 ") as directory:
        location = Path(directory)
        data_file = location / "focus.json"
        wall_color = WallpaperColor().hue()
        assert wall_color is None or 0 <= wall_color <= 360

        store = Store(data_file, notify=False)
        bridge = Bridge(store)
        desktop = Desktop(bridge, location)
        engine = QQmlApplicationEngine()
        warnings = []
        engine.warnings.connect(lambda errors: warnings.extend(error.toString() for error in errors))
        context = engine.rootContext()
        context.setContextProperty("now", bridge)
        context.setContextProperty("appIcon", QUrl.fromLocalFile(str(ICON)))
        engine.load(QUrl.fromLocalFile(str(QML / "Main.qml")))
        try:
            assert engine.rootObjects(), warnings
            window = engine.rootObjects()[0]
            assert isinstance(window, QQuickWindow)
            desktop.attach(window)
            QTest.qWait(350)
            assert window.isVisible() and not window.grabWindow().isNull()
            assert bridge.addTask("练习中文", True)
            assert bridge.setGoal("每天专注一小时")
            assert bridge.setDuration(2)
            assert bridge.setSetting("dark", True)
            assert bridge.set_overlay_opacity(50)
            task = bridge.todayTasks[0]
            assert bridge.selectTask(task["id"], task["name"])
            bridge.toggleTimer(bridge.taskTitle)
            assert bridge.status == "running" and window.property("immersive")
            bridge.floatTimer()
            QTest.qWait(200)
            assert window.windowState() == Qt.WindowState.WindowMinimized
            assert desktop.overlay.isVisible()
            assert desktop.overlay.windowFlags() & Qt.WindowType.WindowStaysOnTopHint
            desktop.overlay.restored.emit()
            QTest.qWait(75)
            assert not desktop.overlay.isVisible() and window.windowState() != Qt.WindowState.WindowMinimized
            for _ in range(50):
                if bridge.status == "completed":
                    break
                QTest.qWait(100)
            assert bridge.status == "completed"
            assert sum(store.snapshot()["days"].values()) == 2
            assert bridge.canCompleteTask
            bridge.completeTask()
            saved = Store(data_file, notify=False).snapshot()
            assert saved["tasks"][0]["done"]
            assert saved["settings"]["dark"] and saved["settings"]["overlayOpacity"] == 50
            assert saved["settings"]["goal"] == "每天专注一小时" and len(saved["records"]) == 1
            bridge.deleteRecord(saved["records"][0]["id"])
            assert not Store(data_file, notify=False).snapshot()["records"]
            bridge.undoDelete()
            assert Store(data_file, notify=False).snapshot()["records"] == saved["records"]
            assert not warnings, warnings
        finally:
            desktop.overlay.hide()
            sip.delete(engine)

    alerts = []
    with TemporaryDirectory() as directory:
        store = Store(Path(directory) / "focus.json",
                      completion_alert=lambda note, **options: alerts.append((note, options)))
        store.action({"action": "duration", "seconds": 1}, now=100)
        store.action({"action": "start", "task": "提示"}, now=100)
        store.tick(now=101)
        assert alerts == [("提示", {"sound": True, "notification": True})]
    print("Native Windows Qt, timer, floating window, settings and persisted records passed.")


if __name__ == "__main__":
    main()
