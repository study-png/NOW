"""Local persistence and wall-clock timer for NOW."""
from datetime import date, datetime, time as midnight, timedelta
import json
import math
import os
from pathlib import Path
import shutil
import subprocess
from threading import RLock
import time
from tempfile import NamedTemporaryFile
from uuid import UUID, uuid4

APP = Path(__file__).resolve().parent / "assets"
APP_NAME = "NOW"
MAX_DURATION = 999 * 60 + 59


def default_state():
    return {
        "timer": {"duration": 1500, "remaining": 1500, "started": None,
                  "segments": [], "task": "", "status": "ready"},
        "tasks": [],
        "records": [],
        "settings": {"wallpaper": False, "sound": True, "notification": True, "goal": "",
                     "dark": False, "overlayOpacity": 65},
    }


def save_json(path, value):
    path.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
    handle = NamedTemporaryFile(mode="w", dir=path.parent, prefix=f".{path.name}.",
                                encoding="utf-8", delete=False)
    temporary = Path(handle.name)
    try:
        with handle:
            handle.write(json.dumps(value, ensure_ascii=False, separators=(",", ":")))
            handle.flush()
            os.fsync(handle.fileno())
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def name_from(value, allow_empty=False):
    if isinstance(value, str):
        result = value.strip()
        if len(result) <= 180 and (result or allow_empty):
            return result
    raise ValueError("任务名称需在 1–180 字以内。")


def date_from(value):
    try:
        parsed = date.fromisoformat(value)
        if 1900 <= parsed.year <= 2199 and parsed.isoformat() == value:
            return value
    except (ValueError, TypeError):
        pass
    raise ValueError("请选择有效的日期。")


def duration_from(value):
    if type(value) is int and 1 <= value <= MAX_DURATION:
        return value
    raise ValueError("请输入 1 秒至 999 分 59 秒的时长。")


def portions(segments):
    """Assign active seconds to local calendar days, including midnight crossings."""
    totals = {}
    for start, end in segments:
        cursor = start
        while cursor < end:
            day = datetime.fromtimestamp(cursor).date()
            next_day = datetime.combine(day + timedelta(days=1), midnight()).timestamp()
            boundary = min(next_day, end)
            key = day.isoformat()
            totals[key] = totals.get(key, 0) + boundary - cursor
            cursor = boundary
    return totals


def round_portions(totals):
    """Use whole seconds and keep their sum equal to the saved session duration."""
    result = {day: math.floor(seconds) for day, seconds in totals.items()}
    remaining = round(sum(totals.values())) - sum(result.values())
    ordered = sorted(totals, key=lambda day: totals[day] - result[day], reverse=True)
    for day in ordered[:remaining]:
        result[day] += 1
    return {day: seconds for day, seconds in result.items() if seconds}


class Store:
    def __init__(self, path, wall_color=None, notify=True, completion_alert=None):
        self.path = path
        self.wall_color = wall_color
        self.notify = notify
        self.completion_alert = completion_alert
        self.lock = RLock()
        self.state = default_state()
        if path.is_file():
            with path.open(encoding="utf-8") as handle:
                loaded = json.load(handle)
            settings = self.state["settings"] | loaded.get("settings", {})
            self.state.update(loaded)
            self.state["settings"] = settings
        self.revision = 0
        self.last_deleted = None
        self._totals = None

    def _begin_change(self):
        # Records are immutable once created. Copy the lists and only the mutable rows.
        previous = self.state
        timer = previous["timer"]
        self.state = {
            **previous,
            "timer": {**timer, "segments": timer["segments"].copy()},
            "settings": previous["settings"].copy(),
            "tasks": [task.copy() for task in previous["tasks"]],
            "records": previous["records"].copy(),
        }
        return previous

    def save(self):
        save_json(self.path, self.state)
        self.revision += 1

    def tick(self, now=None):
        now = time.time() if now is None else now
        with self.lock:
            timer = self.state["timer"]
            if timer["status"] != "running" or now < timer["started"] + timer["remaining"]:
                return
            previous = self._begin_change()
            try:
                self.finish(timer["started"] + timer["remaining"], "completed")
                self.save()
            except OSError:
                self.state = previous
                raise
            if self.notify:
                self.alert(timer)

    def snapshot(self, now=None):
        with self.lock:
            self.tick(now)
            timer = self.state["timer"]
            settings = self.state["settings"]
            if self._totals is None:
                calendar = {}
                for record in self.state["records"]:
                    for day, seconds in record["days"].items():
                        calendar[day] = calendar.get(day, 0) + seconds
                self._totals = calendar
            return {
                "serverNow": time.time() if now is None else now,
                "revision": self.revision, "timer": timer.copy(),
                "tasks": [task.copy() for task in self.state["tasks"]],
                "records": self.state["records"][::-1],
                "days": self._totals.copy(), "settings": settings.copy(),
            }

    def countdown(self):
        with self.lock:
            now = time.time()
            self.tick(now)
            timer = self.state["timer"]
            remaining = timer["remaining"]
            if timer["status"] == "running":
                remaining = max(0, remaining - max(0, now - timer["started"]))
            return {"status": timer["status"], "seconds": remaining}

    def action(self, data, now=None):
        if not isinstance(data, dict):
            raise ValueError("请求格式有误。")
        now = time.time() if now is None else now
        with self.lock:
            was_running = self.state["timer"]["status"] == "running"
            self.tick(now)
            kind = data.get("action")
            if was_running and self.state["timer"]["status"] == "completed" and kind in ("pause", "finish"):
                return self.snapshot(now)
            if not isinstance(kind, str):
                raise ValueError("操作无效。")
            previous = self._begin_change()
            previous_deleted = self.last_deleted
            timer = self.state["timer"]
            try:
                if kind in {"duration", "start", "pause", "resume", "finish", "reset", "draft"}:
                    self.timer_action(kind, data, timer, now)
                elif kind in {"add", "toggle", "edit", "delete"}:
                    self.task_action(kind, data)
                elif kind == "delete_record":
                    self.delete_record(data.get("id"))
                elif kind == "undo_delete":
                    if not self.last_deleted:
                        raise ValueError("没有可撤销的删除。")
                    collection, index, row = self.last_deleted
                    if any(item["id"] == row["id"] for item in self.state[collection]):
                        raise ValueError("这项内容已经存在。")
                    self.state[collection].insert(index, row)
                    self.last_deleted = None
                    self._totals = None
                elif kind == "overlay_opacity":
                    value = data.get("value")
                    if type(value) is not int or not 25 <= value <= 100:
                        raise ValueError("透明度设置无效。")
                    self.state["settings"]["overlayOpacity"] = value
                elif kind == "setting":
                    key, value = data.get("key"), data.get("value")
                    if key not in ("wallpaper", "sound", "notification", "dark") or type(value) is not bool:
                        raise ValueError("设置无效。")
                    self.state["settings"][key] = value
                elif kind == "goal":
                    goal = data.get("value")
                    if not isinstance(goal, str) or len(goal.strip()) > 140:
                        raise ValueError("长期目标需在 140 字以内。")
                    self.state["settings"]["goal"] = " ".join(goal.split())
                else:
                    raise ValueError("操作无效。")
                if self.state != previous:
                    self.save()
            except (ValueError, OSError):
                self.state = previous
                self.last_deleted = previous_deleted
                self._totals = None
                raise
            return self.snapshot(now)

    def timer_action(self, kind, data, timer, now):
        status = timer["status"]
        active = status in {"running", "paused"}
        if kind in {"duration", "start", "draft"} and active:
            raise ValueError("请先结束当前专注。")
        if kind in {"pause", "resume", "finish"} and not active:
            raise ValueError("当前没有进行中的专注。")
        if kind == "duration":
            duration = duration_from(data.get("seconds"))
            timer.update(duration=duration, remaining=duration, status="ready")
        elif kind == "draft":
            task_id = data.get("task_id")
            title = name_from(data.get("task"), allow_empty=True)
            if task_id is not None and not any(item["id"] == task_id and item["name"] == title
                                               for item in self.state["tasks"]):
                raise ValueError("这项计划已变更，请重新选择。")
            if timer["status"] in {"completed", "stopped"} and (title != timer["task"] or task_id is not None):
                timer.update(status="ready", remaining=timer["duration"])
            timer.update(task=title, task_id=task_id)
        elif kind == "start":
            task = name_from(data.get("task", timer["task"]), allow_empty=True)
            if task != timer["task"]:
                timer.pop("task_id", None)
            timer.update(task=task, started=now, remaining=timer["duration"], segments=[], status="running")
        elif kind == "pause" and status == "running":
            self.close_segment(timer, now)
            timer["status"] = "paused"
        elif kind == "resume" and status == "paused":
            timer.update(started=now, status="running")
        elif kind == "finish":
            self.finish(now, "stopped")
        elif kind == "reset":
            timer.update(remaining=timer["duration"], started=None, segments=[], status="ready")

    @staticmethod
    def close_segment(timer, now):
        if timer["started"] is None:
            return
        start = timer["started"]
        end = max(start, min(now, start + timer["remaining"]))
        timer["remaining"] = max(0, timer["remaining"] - (end - start))
        if end > start:
            timer["segments"].append([start, end])
        timer["started"] = None

    def finish(self, now, status):
        timer = self.state["timer"]
        self.close_segment(timer, now)
        daily = round_portions(portions(timer["segments"]))
        seconds = sum(daily.values())
        if seconds > 0:
            self._totals = None
            self.state["records"].append({
                "id": uuid4().hex, "task": timer["task"], "seconds": seconds,
                "ended": now, "days": daily, "status": status,
            })
        remaining = 0 if status == "completed" else timer["duration"]
        self.state["timer"] = {
            "duration": timer["duration"], "remaining": remaining, "started": None,
            "segments": [], "task": timer["task"], "status": status, "task_id": timer.get("task_id"),
        }

    def delete_record(self, record_id):
        records = self.state["records"]
        for index, record in enumerate(records):
            if record["id"] == record_id:
                self.last_deleted = ("records", index, records.pop(index))
                self._totals = None
                return
        raise ValueError("找不到这条专注记录，可能已经删除。")

    def task_action(self, kind, data):
        tasks = self.state["tasks"]
        if kind == "add":
            name = name_from(data.get("name"))
            day = date_from(data.get("day"))
            provided_id = data.get("id")
            if provided_id is None:
                task_id = uuid4().hex
            else:
                try:
                    task_id = UUID(provided_id).hex if isinstance(provided_id, str) else None
                except ValueError:
                    task_id = None
                if task_id is None:
                    raise ValueError("任务标识无效。")
                if any(task["id"] == task_id for task in tasks):
                    return
            tasks.append({"id": task_id, "name": name, "day": day, "done": False})
            return
        task = next((task for task in tasks if task["id"] == data.get("id")), None)
        if task is None:
            raise ValueError("找不到这项任务。")
        if kind == "delete":
            index = tasks.index(task)
            self.last_deleted = ("tasks", index, tasks.pop(index))
        elif kind == "edit":
            task["name"] = name_from(data.get("name"))
            timer = self.state["timer"]
            if timer.get("task_id") == task["id"] and timer["status"] == "ready":
                timer["task"] = task["name"]
        elif type(data.get("done")) is bool:
            task["done"] = data["done"]
        else:
            raise ValueError("任务状态无效。")

    def alert(self, timer):
        settings = self.state["settings"]
        note = timer["task"] or "这一段专注已完成。"
        if self.completion_alert is not None:
            self.completion_alert(note, sound=settings["sound"], notification=settings["notification"])
            return
        notify_send = shutil.which("notify-send")
        player = shutil.which("paplay")
        if settings["notification"] and notify_send:
            launch_detached([notify_send, "-a", APP_NAME, "-i", str(APP / "now.png"),
                             "--", "专注时间到", note])
        sound = Path("/usr/share/sounds/freedesktop/stereo/complete.oga")
        if settings["sound"] and player and sound.exists():
            launch_detached([player, "--volume=40000", str(sound)])


def launch_detached(command):
    try:
        # The process object stays tracked by subprocess until the child exits.
        return subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                                stdin=subprocess.DEVNULL, start_new_session=True)
    except OSError:
        return None
