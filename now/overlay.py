"""Translucent native countdown widget, fed directly by the application bridge."""
from PyQt6.QtCore import QPoint, QPointF, Qt, pyqtSignal
from PyQt6.QtGui import QColor, QFont, QFontMetrics, QPainter, QPainterPath, QPen
from PyQt6.QtWidgets import QMenu, QWidget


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
        self.update()

    def paintEvent(self, event):
        painter = QPainter(self)
        painter.setRenderHint(QPainter.RenderHint.Antialiasing)
        timer = self.bridge.countdown
        self.digits.setPixelSize(29 if len(timer) > 5 else 33)
        self._lettering(painter, timer, self.digits, 21, QColor(28, 49, 74, 166), QColor(247, 252, 255, 145))
        if self.bridge.goal:
            label = QFontMetrics(self.goal_font).elidedText(self.bridge.goal, Qt.TextElideMode.ElideRight, self.width() - 12)
            self._lettering(painter, label, self.goal_font, 44, QColor(52, 72, 100, 150), QColor(250, 253, 255, 125), 1.0)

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
        hide = menu.addAction("隐藏悬浮计时")
        choice = menu.exec(event.globalPos())
        if choice is restore:
            self.restored.emit()
        elif choice is hide:
            self.hide()
