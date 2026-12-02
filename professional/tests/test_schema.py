import sqlite3
import unittest
from pathlib import Path

class SchemaTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        self.db.execute("PRAGMA foreign_keys=ON")
        self.db.executescript((Path(__file__).resolve().parents[1] / "data/migrations/001_initial.sql").read_text())
        self.db.execute("INSERT INTO companies VALUES ('c1','Company','2026-12-02T00:00:00Z')")
        self.db.execute("INSERT INTO devices(id,company_id,remote_id,name) VALUES ('d1','c1','123','PC')")

    def test_company_required(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("INSERT INTO devices(id,company_id,remote_id,name) VALUES ('d2','missing','456','PC')")

    def test_duplicate_remote_id_in_company(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("INSERT INTO devices(id,company_id,remote_id,name) VALUES ('d2','c1','123','PC')")

    def test_history_survives_device_deletion(self):
        self.db.execute("INSERT INTO sessions(id,device_id,remote_id,started_at,outcome) VALUES ('s1','d1','123','2026-12-02T00:00:00Z','ended')")
        self.db.execute("DELETE FROM devices WHERE id='d1'")
        self.assertEqual(self.db.execute("SELECT device_id,remote_id FROM sessions").fetchone(), (None,'123'))

    def test_no_password_column(self):
        columns = [row[1] for row in self.db.execute("PRAGMA table_info(devices)")]
        self.assertIn("credential_ref", columns)
        self.assertNotIn("password", columns)

if __name__ == "__main__":
    unittest.main()
