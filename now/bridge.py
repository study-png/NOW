"""In-process Qt bridge between the native interface and the focus store."""
import calendar
from datetime import date, datetime, timedelta
from math import ceil
import sys

from PyQt6.QtCore import QObject, QRunnable, QThreadPool, QTimer, Qt, pyqtProperty, pyqtSignal, pyqtSlot

from .store import date_from
from .wallpaper import DEFAULT_HUE

WEEKDAYS = "一二三四五六日"
ACTIVE_STATES = ("running", "paused")
LABELS = {"ready": "准备就绪", "running": "正在专注", "paused": "已暂停",
          "completed": "本轮完成", "stopped": "本轮结束"}
QUOTES = (
    "先专注眼前的一小步。", "把注意力，留给真正重要的事。",
    "慢一点也好，继续向前就好。", "现在的每一分钟，都在积累。",
    "步子虽小，走过的路都算数。", "从一件小事开始，把它做好。",
    "给自己一段安静而专注的时间。", "进步藏在每一次认真里。",
)


def duration_label(seconds, *, exact=False):
    hours, remainder = divmod(seconds, 3600)
    minutes, remainder = divmod(remainder, 60)
    if hours:
        return f"{hours} 小时 {minutes} 分钟" + (f" {remainder} 秒" if exact and remainder else "")
    if minutes:
        return f"{minutes} 分钟" + (f" {remainder} 秒" if remainder else "")
    return f"{remainder} 秒" if remainder else "0 分钟"


def month_step(day, increment):
    year, month = divmod(day.year * 12 + day.month - 1 + increment, 12)
    return date(year, month + 1, 1)


class Bridge(QObject):
    updated = pyqtSignal()
    undoAvailable = pyqtSignal(str)
    taskSelected = pyqtSignal(str)
    wallpaperChanged = pyqtSignal()
    wallpaperReady = pyqtSignal(object)
    clockChanged = pyqtSignal()
    countdownChanged = pyqtSignal()
    planChanged = pyqtSignal()
    statsChanged = pyqtSignal()
    toast = pyqtSignal(str)
    focusEntered = pyqtSignal()
    floatingRequested = pyqtSignal()
    dashboardRequested = pyqtSignal()
    closeRequested = pyqtSignal()
    floatingEnded = pyqtSignal()

    def __init__(self, store):
        super().__init__()
        self.store = store
        self._today = date.today()
        self._selected = self._today
        self._calendar = self._today.replace(day=1)
        self._range = "week"
        self._anchor = self._today
        self._chart_day = ""
        self._clock = ""
        self._second = None
        self._wallpaper = store.wall_color
        self._sampling = False
        self._wallpaper_hue = None
        self.wallpaperReady.connect(self._receive_wallpaper)
        self._state = self.store.snapshot()
        self._revision = self.store.revision
        self._error = ""
        self.ticker = QTimer(self)
        self.ticker.setTimerType(Qt.TimerType.PreciseTimer)
        self.ticker.setSingleShot(True)
        self.ticker.timeout.connect(self._tick)
        self.wallpaper_ticker = QTimer(self)
        self.wallpaper_ticker.setInterval(15000)
        self.wallpaper_ticker.timeout.connect(self._refresh_wallpaper)
        self._sync_wallpaper()
        self._tick()

    def _update(self, snapshot):
        previous = self._state
        self._state = snapshot
        self._revision = self.store.revision
        if previous["settings"]["wallpaper"] != self.settings["wallpaper"]:
            self._sync_wallpaper()
        self.updated.emit()
        if previous["tasks"] != snapshot["tasks"]:
            self.planChanged.emit()
        if previous["records"] != snapshot["records"]:
            self.statsChanged.emit()

    def _sync_wallpaper(self):
        if self.settings["wallpaper"] and self._wallpaper:
            self.wallpaper_ticker.start()
            self._refresh_wallpaper()
        else:
            self.wallpaper_ticker.stop()
            self._wallpaper_hue = None
        self.wallpaperChanged.emit()

    def _refresh_wallpaper(self):
        if self._sampling or not self._wallpaper or not self.settings["wallpaper"]:
            return
        self._sampling = True

        def sample():
            try:
                hue = self._wallpaper.hue()
            except Exception:
                hue = None
            self.wallpaperReady.emit(hue)

        QThreadPool.globalInstance().start(QRunnable.create(sample))

    @pyqtSlot(object)
    def _receive_wallpaper(self, hue):
        self._sampling = False
        if self.settings["wallpaper"]:
            self._wallpaper_hue = hue
            self.wallpaperChanged.emit()

    def _notify_store_error(self):
        message = "本机数据暂时无法保存，请稍后重试。"
        if self._error != message:
            self._error = message
            self.toast.emit(message)

    def _tick(self):
        local = datetime.now()
        clock = local.strftime("%H:%M")
        if local.date() != self._today:
            old_day = self._today
            self._today = local.date()
            if self._selected == old_day:
                self._selected = self._today
                self._calendar = self._today.replace(day=1)
            if self._anchor == old_day:
                self._anchor = self._today
            self.updated.emit()
            self.planChanged.emit()
            self.statsChanged.emit()
        if clock != self._clock:
            self._clock = clock
            self.clockChanged.emit()
        try:
            frame = self.store.countdown()
            if self._revision != self.store.revision:
                completed = self._state["timer"]["status"] == "running" and frame["status"] == "completed"
                self._update(self.store.snapshot())
                if completed:
                    self.floatingEnded.emit()
                    self.toast.emit("专注时间到，记录已保存。")
            remaining = max(0, ceil(frame["seconds"]))
            if remaining != self._second:
                self._second = remaining
                self.countdownChanged.emit()
            self._error = ""
            if frame["status"] == "running":
                # Wake at the next visible second, even after a pause or a late event.
                delay = ceil((frame["seconds"] - remaining + 1) * 1000)
                self.ticker.start(max(1, delay))
            else:
                # Keep the clock and midnight rollover current without polling at 5 Hz.
                self.ticker.start(min(15000, (60 - local.second) * 1000 - local.microsecond // 1000))
        except OSError:
            self._notify_store_error()
            self.ticker.start(1000)

    def _action(self, action, **fields):
        try:
            snapshot = self.store.action({"action": action, **fields})
            status = self._state["timer"]["status"]
            self._update(snapshot)
            self._tick()
            if status in ACTIVE_STATES and self.status not in ACTIVE_STATES:
                self.floatingEnded.emit()
                if self.status == "completed":
                    self.toast.emit("专注时间到，记录已保存。")
            return True
        except ValueError as error:
            self.toast.emit(str(error))
        except OSError:
            self._notify_store_error()
        return False

    @pyqtProperty(str, notify=clockChanged)
    def clock(self):
        return self._clock

    @pyqtProperty(str, notify=updated)
    def dateLabel(self):
        day = self._today
        return f"{day.year}年{day.month}月{day.day}日 · 星期{WEEKDAYS[day.weekday()]}"

    @pyqtProperty(str, notify=updated)
    def quote(self):
        return QUOTES[self._today.toordinal() % len(QUOTES)]

    @pyqtProperty(float, notify=wallpaperChanged)
    def hue(self):
        return float(self._wallpaper_hue if self._wallpaper_hue is not None else DEFAULT_HUE)

    @pyqtProperty(str, constant=True)
    def uiFont(self):
        return "Microsoft YaHei UI" if sys.platform == "win32" else "MiSans"

    @pyqtProperty(str, constant=True)
    def numberFont(self):
        return "Segoe UI" if sys.platform == "win32" else "Inter"

    @pyqtProperty(str, notify=updated)
    def goal(self):
        return self._state["settings"]["goal"]

    @pyqtProperty("QVariantMap", notify=updated)
    def settings(self):
        return self._state["settings"]

    @pyqtProperty(str, notify=wallpaperChanged)
    def wallpaperStatus(self):
        if not self.settings["wallpaper"]:
            return "自动提取当前壁纸的颜色"
        if self._sampling and self._wallpaper_hue is None:
            return "正在读取壁纸颜色…"
        return "已取色，随壁纸更新" if self._wallpaper_hue is not None else "当前壁纸无法取色，使用默认配色"

    @pyqtProperty(str, notify=updated)
    def status(self):
        return self._state["timer"]["status"]

    @pyqtProperty(str, notify=updated)
    def statusLabel(self):
        return LABELS[self.status]

    @pyqtProperty(str, notify=updated)
    def taskTitle(self):
        return self._state["timer"]["task"]

    @pyqtProperty(int, notify=updated)
    def duration(self):
        return self._state["timer"]["duration"]

    @pyqtProperty(bool, notify=updated)
    def active(self):
        return self.status in ACTIVE_STATES

    @pyqtProperty(str, notify=countdownChanged)
    def countdown(self):
        mins, seconds = divmod(self._second or 0, 60)
        return f"{mins:02d}:{seconds:02d}"

    @pyqtProperty(float, notify=countdownChanged)
    def progress(self):
        return min(1., (self._second or 0) / self.duration)

    @pyqtSlot(int, result=bool)
    def setDuration(self, seconds):
        return self._action("duration", seconds=seconds)

    @pyqtSlot(str, result=bool)
    def setDraft(self, task):
        return self._action("draft", task=task)

    @pyqtSlot(str, str, result=bool)
    def selectTask(self, task_id, title):
        if self._action("draft", task=title, task_id=task_id):
            self.taskSelected.emit(title)
            return True
        return False

    @pyqtProperty(bool, notify=updated)
    def canCompleteTask(self):
        timer = self._state["timer"]
        return timer["status"] in {"completed", "stopped"} and any(
            item["id"] == timer.get("task_id") and not item["done"] and item["name"] == timer["task"]
            for item in self._state["tasks"]
        )

    @pyqtSlot()
    def completeTask(self):
        if self.canCompleteTask and self.toggleTask(self._state["timer"]["task_id"], True):
            self.toast.emit("计划已勾选完成。")

    @pyqtSlot(str)
    def toggleTimer(self, task):
        if self.status == "running":
            self._action("pause")
        elif self.status == "paused":
            self._action("resume")
        elif self._action("start", task=task):
            self.focusEntered.emit()

    @pyqtSlot()
    def finishTimer(self):
        if self._action("finish") and self.status == "stopped":
            self.toast.emit("本轮专注已记录。")

    @pyqtSlot()
    def resetTimer(self):
        self._action("reset")

    @pyqtSlot()
    def floatTimer(self):
        if self.active:
            self.floatingRequested.emit()

    def set_overlay_opacity(self, value):
        return self._action("overlay_opacity", value=value)

    @pyqtSlot()
    def restoreDashboard(self):
        self.dashboardRequested.emit()

    @pyqtSlot()
    def closeMain(self):
        self.closeRequested.emit()

    @pyqtSlot(str, result=bool)
    def setGoal(self, value):
        return self._action("goal", value=value)

    @pyqtSlot(str, bool, result=bool)
    def setSetting(self, key, value):
        return self._action("setting", key=key, value=value)

    def _tasks(self, day):
        return [task for task in self._state["tasks"] if task["day"] == day.isoformat()]

    @pyqtProperty("QVariantList", notify=planChanged)
    def todayTasks(self):
        return self._tasks(self._today)

    @pyqtProperty(int, notify=planChanged)
    def todayDone(self):
        return sum(task["done"] for task in self.todayTasks)

    @pyqtProperty("QVariantList", notify=planChanged)
    def planTasks(self):
        return self._tasks(self._selected)

    @pyqtProperty(str, notify=planChanged)
    def planDate(self):
        return self._selected.isoformat()

    @pyqtProperty(str, notify=planChanged)
    def planLabel(self):
        return "今日待办" if self._selected == self._today else f"{self._selected.month}月{self._selected.day}日待办"

    @pyqtProperty(str, notify=planChanged)
    def monthLabel(self):
        return f"{self._calendar.year} 年 {self._calendar.month} 月"

    @pyqtProperty("QVariantList", notify=planChanged)
    def calendarDays(self):
        occupied = {task["day"] for task in self._state["tasks"]}
        start = self._calendar - timedelta(days=self._calendar.weekday())
        entries = []
        for offset in range(42):
            day = start + timedelta(days=offset)
            key = day.isoformat()
            entries.append({"key": key, "label": str(day.day), "inMonth": day.month == self._calendar.month,
                            "hasTask": key in occupied, "today": day == self._today, "selected": day == self._selected})
        return entries

    @pyqtSlot(str, result=bool)
    def selectDate(self, value):
        try:
            self._selected = date.fromisoformat(date_from(value.strip()))
            self._calendar = self._selected.replace(day=1)
            self.planChanged.emit()
            return True
        except ValueError as error:
            self.toast.emit(str(error))
            return False

    @pyqtSlot()
    def selectToday(self):
        self.selectDate(self._today.isoformat())

    @pyqtSlot(int)
    def moveDay(self, count):
        self.selectDate((self._selected + timedelta(days=count)).isoformat())

    @pyqtSlot(int)
    def moveMonth(self, count):
        target = month_step(self._calendar, count)
        if 1900 <= target.year <= 2199:
            self._calendar = target
            self.planChanged.emit()

    @pyqtSlot(str, bool, result=bool)
    def addTask(self, title, today):
        day = self._today if today else self._selected
        return self._action("add", name=title, day=day.isoformat())

    @pyqtSlot(str, bool, result=bool)
    def toggleTask(self, task_id, done):
        return self._action("toggle", id=task_id, done=done)

    @pyqtSlot(str, str, result=bool)
    def editTask(self, task_id, name):
        return self._action("edit", id=task_id, name=name)

    @pyqtSlot(str, result=bool)
    def deleteTask(self, task_id):
        if not self._action("delete", id=task_id):
            return False
        self.undoAvailable.emit("任务已删除")
        return True

    @pyqtSlot()
    def undoDelete(self):
        if self._action("undo_delete"):
            self.toast.emit("已恢复删除的内容。")

    @staticmethod
    def _period(kind, anchor):
        if kind == "day":
            return [anchor]
        if kind == "week":
            first = anchor - timedelta(days=anchor.weekday())
            length = 7
        else:
            first = anchor.replace(day=1)
            length = calendar.monthrange(anchor.year, anchor.month)[1]
        return [first + timedelta(days=offset) for offset in range(length)]

    @pyqtProperty("QVariantList", notify=statsChanged)
    def metrics(self):
        totals = self._state["days"]
        return [{"label": label, "value": duration_label(sum(totals.get(day.isoformat(), 0)
                 for day in self._period(kind, self._today))), "icon": icon}
                for kind, label, icon in (("day", "今日专注", "clock"), ("week", "本周专注", "calendar"),
                                          ("month", "本月专注", "chart"))]

    @pyqtProperty(str, notify=statsChanged)
    def statsRange(self):
        return self._range

    @pyqtProperty(str, notify=statsChanged)
    def rangeLabel(self):
        days = self._period(self._range, self._anchor)
        first, last = days[0], days[-1]
        return f"{first.year} 年 · {first.month}月{first.day}日 – {last.month}月{last.day}日"

    @pyqtProperty(bool, notify=statsChanged)
    def hasNextPeriod(self):
        return self._period(self._range, self._anchor)[0] < self._period(self._range, self._today)[0]

    @pyqtProperty("QVariantList", notify=statsChanged)
    def chart(self):
        totals = self._state["days"]
        days = self._period(self._range, self._anchor)
        values = [totals.get(day.isoformat(), 0) for day in days]
        peak = max(1, *values)
        return [{"key": day.isoformat(), "label": WEEKDAYS[day.weekday()] if self._range == "week" else
                 str(day.day) if day.day == 1 or day.day % 5 == 0 else "", "fill": seconds / peak,
                 "selected": day.isoformat() == self._chart_day,
                 "detail": f"{day.month}月{day.day}日 · {duration_label(seconds, exact=True)}"}
                for day, seconds in zip(days, values)]

    @pyqtProperty(str, notify=statsChanged)
    def chartCaption(self):
        totals = self._state["days"]
        if self._chart_day:
            day = date.fromisoformat(self._chart_day)
            return f"{day.month}月{day.day}日 · {duration_label(totals.get(self._chart_day, 0))}"
        values = [totals.get(day.isoformat(), 0) for day in self._period(self._range, self._anchor)]
        return f"累计 {duration_label(sum(values))} · {sum(value > 0 for value in values)} 天有专注记录"

    @pyqtProperty("QVariantList", notify=statsChanged)
    def history(self):
        dates = {self._chart_day} if self._chart_day else {day.isoformat() for day in self._period(self._range, self._anchor)}
        rows = []
        for record in self._state["records"]:
            total = sum(seconds for day, seconds in record["days"].items() if day in dates)
            if total:
                ended = datetime.fromtimestamp(record["ended"])
                name = record["task"] or "专注"
                full_duration = duration_label(record["seconds"], exact=True)
                detail = f"{name}\n{ended:%Y-%m-%d %H:%M} · {full_duration}\n删除后会重新计算专注时长。"
                if len(record["days"]) > 1:
                    detail += "跨日时长会从对应日期一并扣除。"
                rows.append({"id": record["id"], "task": name, "when": f"{ended.month}月{ended.day}日 {ended:%H:%M}",
                             "duration": duration_label(total), "deleteDetail": detail})
        return rows

    @pyqtSlot(str)
    def deleteRecord(self, record_id):
        if self._action("delete_record", id=record_id):
            self.undoAvailable.emit("专注记录已删除")

    @pyqtSlot(str)
    def selectRange(self, kind):
        if kind in ("week", "month"):
            self._range = kind
            self._anchor = self._today
            self._chart_day = ""
            self.statsChanged.emit()

    @pyqtSlot(int)
    def movePeriod(self, count):
        if count > 0 and not self.hasNextPeriod:
            return
        target = self._anchor + timedelta(weeks=count) if self._range == "week" else month_step(self._anchor, count)
        if 1900 <= target.year <= 2199:
            self._anchor = target
            self._chart_day = ""
            self.statsChanged.emit()

    @pyqtSlot(str)
    def selectChartDay(self, key):
        if key in {day.isoformat() for day in self._period(self._range, self._anchor)}:
            self._chart_day = "" if self._chart_day == key else key
            self.statsChanged.emit()
