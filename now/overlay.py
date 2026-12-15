"""Translucent native countdown widget, fed directly by the application bridge."""
from PyQt6.QtCore import QPoint, QPointF, Qt, pyqtSignal
from PyQt6.QtGui import QColor, QFont, QFontMetrics, QPainter, QPainterPath, QPen
from PyQt6.QtWidgets import QApplication, QMenu, QWidget


class Overlay(QWidget):
    restored = pyqtSignal()
    moved = pyqtSignal()

    def __init__(self, bridge):
        flags = (Qt.WindowType.Window | Qt.WindowType.FramelessWindowHint
                 | Qt.WindowType.WindowStaysOnTopHint | Qt.WindowType.WindowDoesNotAcceptFocus)
        super().__init__(flags=flags)
        self.bridge = bridge
        self.setObjectName("floatingWindow")
        self.setWindowTitle("NOW · 悬浮计时")
        self.setAccessibleName("悬浮倒计时")
        self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground)
        self.setAttribute(Qt.WidgetAttribute.WA_ShowWithoutActivating)
        self.setCursor(Qt.CursorShape.OpenHandCursor)
        self.digits = QFont(bridge.numberFont)
        self.digits.setPixelSize(33)
        self.digits.setWeight(QFont.Weight.DemiBold)
        self.goal_font = QFont(bridge.uiFont)
        self.goal_font.setPixelSize(11)
        self.anchor = None
        self.start = QPoint()
        self.dragging = False
        bridge.updated.connect(self._resize)
        bridge.countdownChanged.connect(self.update)
        self._resize()

    def _resize(self):
        goal = self.bridge.goal
        if goal:
            width = QFontMetrics(self.goal_font).horizontalAdvance(goal) + 24
            self.setFixedSize(max(145, min(230, width)), 57)
        else:
            self.setFixedSize(139, 43)
        if self.isVisible():
            self.keep_on_screen()
        self.update()

    def keep_on_screen(self):
        screen = QApplication.screenAt(self.geometry().center()) or self.screen()
        if screen:
            bounds = screen.availableGeometry()
            x = max(bounds.left(), min(self.x(), bounds.right() - self.width() + 1))
            y = max(bounds.top(), min(self.y(), bounds.bottom() - self.height() + 1))
            self.move(x, y)

    def paintEvent(self, event):
        painter = QPainter(self)
        painter.setRenderHint(QPainter.RenderHint.Antialiasing)
        timer = self.bridge.countdown
        self.digits.setPixelSize(29 if len(timer) > 5 else 33)
        light = QColor(247, 252, 255)
        dark = QColor(24, 44, 69)
        ink, outline = (light, dark) if self.bridge.settings["dark"] else (dark, light)
        painter.setOpacity(self.bridge.settings["overlayOpacity"] / 100)
        self._lettering(painter, timer, self.digits, 21, ink, outline)
        if self.bridge.status == "paused":
            painter.setPen(QPen(ink, 2))
            for x in (8, 13):
                painter.drawLine(x, 17, x, 25)
        if self.bridge.goal:
            label = QFontMetrics(self.goal_font).elidedText(self.bridge.goal, Qt.TextElideMode.ElideRight, self.width() - 12)
            self._lettering(painter, label, self.goal_font, 44, ink, outline, 1.0)

    def _lettering(self, painter, text, font, y, ink, outline, width=1.5):
        glyphs = QPainterPath()
        glyphs.addText(QPointF(), font, text)
        center = glyphs.boundingRect().center()
        painter.save()
        painter.translate(self.width() / 2 - center.x(), y - center.y())
        painter.strokePath(glyphs, QPen(outline, width, join=Qt.PenJoinStyle.RoundJoin))
        painter.fillPath(glyphs, ink)
        painter.restore()

    def mousePressEvent(self, event):
        if event.button() != Qt.MouseButton.LeftButton:
            return super().mousePressEvent(event)
        self.anchor = event.globalPosition().toPoint()
        self.start = self.pos()
        self.dragging = False
        self.setCursor(Qt.CursorShape.ClosedHandCursor)
        event.accept()

    def mouseMoveEvent(self, event):
        if self.anchor is None or not event.buttons() & Qt.MouseButton.LeftButton:
            return super().mouseMoveEvent(event)
        offset = event.globalPosition().toPoint() - self.anchor
        if self.dragging or offset.manhattanLength() > 4:
            self.dragging = True
            self.move(self.start + offset)
        event.accept()

    def mouseReleaseEvent(self, event):
        if event.button() != Qt.MouseButton.LeftButton:
            return super().mouseReleaseEvent(event)
        if self.dragging:
            self.keep_on_screen()
            self.moved.emit()
        self.anchor = None
        self.dragging = False
        self.setCursor(Qt.CursorShape.OpenHandCursor)
        event.accept()

    def mouseDoubleClickEvent(self, event):
        if event.button() == Qt.MouseButton.LeftButton:
            self.restored.emit()
        else:
            super().mouseDoubleClickEvent(event)

    def contextMenuEvent(self, event):
        menu = QMenu(self)
        restore = menu.addAction("返回主窗口")
        pause = menu.addAction("继续专注" if self.bridge.status == "paused" else "暂停计时")
        pause.setEnabled(self.bridge.active)
        opacity = menu.addMenu("数字不透明度")
        for percent in (35, 50, 65, 80, 100):
            action = opacity.addAction(f"{percent}%")
            action.setData(percent)
            action.setCheckable(True)
            action.setChecked(self.bridge.settings["overlayOpacity"] == percent)
        hide = menu.addAction("隐藏悬浮计时")
        choice = menu.exec(event.globalPos())
        if choice is restore:
            self.restored.emit()
        elif choice is pause and self.bridge.active:
            self.bridge.toggleTimer(self.bridge.taskTitle)
        elif choice is hide:
            self.hide()
        elif choice in opacity.actions():
            self.bridge.set_overlay_opacity(choice.data())
        menu.deleteLater()
