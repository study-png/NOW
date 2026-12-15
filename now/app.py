"""Run the native NOW application without a browser or HTTP server."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import sys

from PyQt6 import sip
from PyQt6.QtCore import QObject, QPoint, QLockFile, QTimer, Qt, QUrl
from PyQt6.QtGui import QAction, QCursor, QIcon
from PyQt6.QtNetwork import QLocalServer, QLocalSocket
from PyQt6.QtQml import QQmlApplicationEngine
from PyQt6.QtWidgets import QApplication, QMenu, QMessageBox, QSystemTrayIcon

from .bridge import Bridge
from .overlay import Overlay
from .store import APP, APP_NAME, Store, default_state, save_json
from .wallpaper import WallpaperColor, user_dir

QML = Path(__file__).resolve().parent / "qml"
ICON = APP / "now.png"
DESKTOP_ID = "now-focus"


def locations():
    if sys.platform == "win32":
        return user_dir("LOCALAPPDATA", "AppData/Local") / APP_NAME, None
    base = user_dir("XDG_DATA_HOME", ".local/share")
    return base / "now-focus", base / "chengshi-focus" / "focus.json"


def import_legacy(source, target):
    """Copy settled records on first launch without opening the old file for writing."""
    if source is None or target.exists() or not source.is_file():
        return
    with source.open(encoding="utf-8") as handle:
        legacy = json.load(handle)
    data = default_state()
    data["tasks"] = legacy.get("tasks", [])
    data["records"] = legacy.get("records", [])
    for key in ("wallpaper", "sound", "notification"):
        if isinstance(legacy.get("settings", {}).get(key), bool):
            data["settings"][key] = legacy["settings"][key]
    previous_timer = legacy.get("timer", {})
    duration = previous_timer.get("duration")
    if type(duration) is int and 0 < duration < 60000:
        data["timer"].update(duration=duration, remaining=duration)
    if isinstance(previous_timer.get("task"), str):
        data["timer"]["task"] = previous_timer["task"]
    save_json(target, data)


class Desktop(QObject):
    def __init__(self, bridge, location):
        super().__init__()
        self.bridge = bridge
        self.position = location / "window-position.json"
        self.main = None
        self.overlay = Overlay(bridge)
        self.overlay.moved.connect(self.save_overlay_position)
        self.overlay.restored.connect(self.restore)
        QApplication.instance().screenRemoved.connect(self._screen_removed)
        self.restore_state = Qt.WindowState.WindowNoState
        self.tray = QSystemTrayIcon(QIcon(str(ICON)), self)
        self.tray.setToolTip(APP_NAME)
        self.menu = QMenu()
        show = QAction("打开 NOW", self.menu)
        show.triggered.connect(self.restore)
        quit_action = QAction("退出 NOW", self.menu)
        quit_action.triggered.connect(self.quit)
        self.menu.addAction(show)
        self.menu.addAction(quit_action)
        self.tray.setContextMenu(self.menu)
        self.tray.activated.connect(self._tray_activated)
        self.tray.messageClicked.connect(self.restore)
        self.notice_timer = QTimer(self, interval=10000, singleShot=True)
        self.notice_timer.timeout.connect(self._hide_notice)
        self.hide_overlay_timer = QTimer(self, interval=4200, singleShot=True)
        self.hide_overlay_timer.timeout.connect(self._hide_overlay)
        bridge.floatingRequested.connect(self.show_overlay)
        bridge.dashboardRequested.connect(self.restore)
        bridge.closeRequested.connect(self.close_main)
        bridge.floatingEnded.connect(self._finish_overlay)

    def attach(self, window):
        self.main = window

    def _tray_activated(self, reason):
        if reason in (QSystemTrayIcon.ActivationReason.Trigger, QSystemTrayIcon.ActivationReason.DoubleClick):
            self.restore()

    def _hide_notice(self):
        if self.main and self.main.isVisible():
            self.tray.hide()

    def windows_alert(self, note, *, sound, notification):
        if sound:
            import winsound

            try:
                winsound.MessageBeep(winsound.MB_ICONASTERISK)
            except RuntimeError:
                QApplication.beep()
        if notification and self.tray.isSystemTrayAvailable() and self.tray.supportsMessages():
            self.tray.show()
            self.tray.showMessage("专注时间到", note, self.tray.icon())
            self.notice_timer.start()

    def show_overlay(self):
        if not self.main or not self.overlay or not self.bridge.active:
            return
        self.hide_overlay_timer.stop()
        screen = QApplication.screenAt(QCursor.pos()) or self.main.screen()
        if screen:
            bounds = screen.availableGeometry()
            point = QPoint(bounds.right() - self.overlay.width() - 26, bounds.top() + 33)
            try:
                value = json.loads(self.position.read_text(encoding="utf-8"))
                candidate = QPoint(value["x"], value["y"])
                target = QApplication.screenAt(candidate)
                if target and target.availableGeometry().contains(self.overlay.rect().translated(candidate)):
                    point = candidate
            except (OSError, KeyError, ValueError, TypeError, OverflowError):
                pass
            self.overlay.move(point)
        self.restore_state = self.main.windowState()
        self.main.showMinimized()
        self.overlay.show()
        self.overlay.raise_()

    def _screen_removed(self, screen):
        if self.overlay.isVisible():
            QTimer.singleShot(0, self.overlay.keep_on_screen)

    def save_overlay_position(self):
        if self.overlay:
            try:
                pos = self.overlay.pos()
                save_json(self.position, {"x": pos.x(), "y": pos.y()})
            except OSError:
                pass

    def _finish_overlay(self):
        if self.overlay and self.overlay.isVisible():
            if self.bridge.status == "completed":
                self.hide_overlay_timer.start()
            else:
                self._hide_overlay()

    def _hide_overlay(self):
        if self.overlay:
            self.overlay.hide()

    def restore(self):
        self.hide_overlay_timer.stop()
        self.notice_timer.stop()
        self._hide_overlay()
        if self.main:
            if not self.main.isVisible() or self.main.windowState() == Qt.WindowState.WindowMinimized:
                self.main.setWindowState(self.restore_state)
            self.main.show()
            self.main.raise_()
            self.main.requestActivate()
        self.tray.hide()

    def close_main(self):
        self.restore_state = self.main.windowState()
        if self.bridge.active and QSystemTrayIcon.isSystemTrayAvailable():
            self.tray.show()
            self.main.hide()
        elif self.bridge.active:
            self.main.showMinimized()
        else:
            self.quit()

    def quit(self):
        self.tray.hide()
        self._hide_overlay()
        if self.main:
            self.main.hide()
        QApplication.exit(0)


class Seat:
    """One writer for a data directory, with a local socket used only to show the window."""

    def __init__(self, location):
        self.lock = QLockFile(str(location / "instance.lock"))
        owner = str(os.getuid()) if hasattr(os, "getuid") else ""
        suffix = sha256(f"{owner}:{os.path.normcase(location)}".encode()).hexdigest()[:16]
        self.name = DESKTOP_ID + "-" + suffix
        self.listener = None

    def take(self):
        if self.lock.tryLock(0):
            return True
        socket = QLocalSocket()
        socket.connectToServer(self.name)
        if socket.waitForConnected(1000):
            socket.disconnectFromServer()
        return False

    def listen(self, restore):
        listener = QLocalServer()
        listener.setSocketOptions(QLocalServer.SocketOption.UserAccessOption)
        QLocalServer.removeServer(self.name)
        if not listener.listen(self.name):
            raise RuntimeError(listener.errorString())
        self.listener = listener

        def activate():
            while listener.hasPendingConnections():
                socket = listener.nextPendingConnection()
                socket.disconnectFromServer()
                socket.deleteLater()
            restore()

        listener.newConnection.connect(activate)


def main():
    parser = argparse.ArgumentParser(description="NOW")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--preview", action="store_true", help="使用独立的预览版数据和窗口标识")
    mode.add_argument("--data-dir", type=Path, help="用于独立的测试或数据目录")
    args = parser.parse_args()
    default, legacy = locations()
    if args.preview:
        default = default.with_name(default.name + "-preview")
        legacy = None
    location = args.data_dir.expanduser().resolve() if args.data_dir else default
    os.environ.setdefault("QT_QUICK_CONTROLS_STYLE", "Basic")
    # KDE applies keep-above and window movement to XWayland utility windows.
    if "KDE" in os.environ.get("XDG_CURRENT_DESKTOP", "") and os.environ.get("DISPLAY"):
        os.environ.setdefault("QT_QPA_PLATFORM", "xcb")
    # On XWayland, Qt Quick needs Fcitx's Qt plugin rather than the default Compose context.
    if (os.environ.get("QT_QPA_PLATFORM", "").split(":", 1)[0] == "xcb"
            and os.environ.get("XMODIFIERS") == "@im=fcitx"
            and "QT_IM_MODULES" not in os.environ):
        os.environ.setdefault("QT_IM_MODULE", "fcitx")
    if sys.platform == "win32":
        from ctypes import windll

        windll.shell32.SetCurrentProcessExplicitAppUserModelID("Now.FocusTimer.Preview" if args.preview else "Now.FocusTimer")

    desktop_id = DESKTOP_ID + "-test" if args.data_dir else DESKTOP_ID
    if args.preview:
        desktop_id += "-preview"
    app = QApplication([desktop_id])
    name = "NOW · 预览版" if args.preview else APP_NAME
    app.setApplicationDisplayName(APP_NAME + " · 测试" if args.data_dir else name)
    app.setDesktopFileName(desktop_id)
    app.setWindowIcon(QIcon(str(ICON)))
    app.setQuitOnLastWindowClosed(False)
    try:
        location.mkdir(parents=True, exist_ok=True, mode=0o700)
        seat = Seat(location)
        if not seat.take():
            return 0
        database = location / "focus.json"
        if not args.data_dir:
            import_legacy(legacy, database)

        def notify_windows(note, **options):
            # The first state read can complete an expired timer before the tray is ready.
            QTimer.singleShot(0, lambda: desktop.windows_alert(note, **options))

        bridge = Bridge(Store(database, wall_color=WallpaperColor(), notify=not args.data_dir,
                              completion_alert=notify_windows if sys.platform == "win32" else None))
        desktop = Desktop(bridge, location)
        engine = QQmlApplicationEngine()
        context = engine.rootContext()
        context.setContextProperty("now", bridge)
        context.setContextProperty("appIcon", QUrl.fromLocalFile(str(ICON)))
        engine.load(QUrl.fromLocalFile(str(QML / "Main.qml")))
        if not engine.rootObjects():
            raise RuntimeError("The native NOW interface could not be loaded.")
        desktop.attach(engine.rootObjects()[0])
        seat.listen(desktop.restore)
    except (OSError, ValueError, RuntimeError) as error:
        print(f"NOW: {error}", file=sys.stderr)
        QMessageBox.critical(None, APP_NAME, "无法打开 NOW。请检查本机数据与应用文件。")
        return 1
    try:
        return app.exec()
    finally:
        sip.delete(engine)


if __name__ == "__main__":
    raise SystemExit(main())
