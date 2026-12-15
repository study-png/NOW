"""Regression checks for the timer and task transitions using isolated data."""
from datetime import date, datetime, time, timedelta
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from PyQt6.QtCore import QCoreApplication

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from now.bridge import Bridge
from now.store import Store


class SessionTests(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.path = Path(directory.name) / "focus.json"
        self.store = Store(self.path, notify=False)

    def test_undo_after_crossing_midnight(self):
        today = date.today()
        yesterday = today - timedelta(days=1)
        midnight = datetime.combine(today, time()).timestamp()
        self.store.action({"action": "start"}, now=midnight - 45)
        initial = self.store.action({"action": "finish"}, now=midnight + 15)
        record = initial["records"][0]
        self.assertEqual(initial["days"], {yesterday.isoformat(): 45, today.isoformat(): 15})
        deleted = self.store.action({"action": "delete_record", "id": record["id"]})
        self.assertEqual(deleted["days"], {})
        with patch("now.store.save_json", side_effect=OSError("write failed")):
            with self.assertRaises(OSError):
                self.store.action({"action": "undo_delete"})
        self.assertEqual(self.store.snapshot()["days"], {})
        self.assertEqual(Store(self.path).snapshot()["records"], [])
        self.store.action({"action": "undo_delete"})
        self.assertEqual(Store(self.path).snapshot()["days"], initial["days"])
        with self.assertRaises(ValueError):
            self.store.action({"action": "undo_delete"})

    def test_linked_task_identity_and_manual_override(self):
        bridge = Bridge(self.store)
        for _ in range(2):
            bridge.addTask("阅读", True)
        first, second = bridge.todayTasks
        self.assertTrue(bridge.selectTask(second["id"], "阅读"))
        self.store.action({"action": "start"}, now=1000)
        self.store.action({"action": "finish"}, now=1010)
        bridge = Bridge(Store(self.path, notify=False))
        self.assertTrue(bridge.canCompleteTask)
        bridge.completeTask()
        self.assertEqual([task["done"] for task in bridge.todayTasks], [False, True])
        bridge.deleteTask(first["id"])
        bridge.undoDelete()
        self.assertEqual(bridge.todayTasks[0], first)
        bridge.selectTask(first["id"], "阅读")
        bridge.toggleTimer("临时改为写作")
        bridge.finishTimer()
        self.assertFalse(bridge.canCompleteTask)

    def test_finish_at_deadline_only_saves_once(self):
        self.store.action({"action": "duration", "seconds": 5}, now=100)
        self.store.action({"action": "start"}, now=100)
        snapshot = self.store.action({"action": "finish"}, now=105)
        self.assertEqual(snapshot["timer"]["status"], "completed")
        self.assertEqual(len(snapshot["records"]), 1)
        self.assertEqual(snapshot["records"][0]["seconds"], 5)


if __name__ == "__main__":
    app = QCoreApplication([])
    unittest.main()
