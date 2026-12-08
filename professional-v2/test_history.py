import unittest
import tempfile
from pathlib import Path
from history import History

class HistoryTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.path = Path(self.temp.name) / "history.sqlite"
        self.history = History(self.path)
    def tearDown(self):
        self.history.close()
        self.temp.cleanup()
    def record(self):
        return self.history.record("Company", "PC", "123456789", "operator")
    def test_request(self):
        key = self.record()
        row = self.history.recent()[0]
        self.assertEqual((row["id"],row["state"],row["operator"]),(key,"Requested","operator"))
    def test_outcome(self):
        key = self.record()
        self.history.outcome(key,"LaunchRequested")
        self.assertEqual(self.history.recent()[0]["state"],"LaunchRequested")
        with self.assertRaises(KeyError):
            self.history.outcome(key,"LaunchFailed")
    def test_failure(self):
        key = self.record()
        self.history.outcome(key,"LaunchFailed")
        self.assertEqual(self.history.recent()[0]["state"],"LaunchFailed")
    def test_unverified(self):
        key = self.record()
        with self.assertRaises(ValueError):
            self.history.outcome(key,"Connected")
    def test_note_persistence(self):
        key = self.record()
        self.history.note(key,"یادداشت")
        other = History(self.path)
        try:
            self.assertEqual(other.recent()[0]["notes"],"یادداشت")
        finally:
            other.close()
    def test_recent(self):
        self.record()
        key = self.record()
        self.assertEqual([r["id"] for r in self.history.recent(1)],[key])
