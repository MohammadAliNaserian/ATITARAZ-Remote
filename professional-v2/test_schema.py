import sqlite3
import unittest
from pathlib import Path

class SchemaTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript(Path(__file__).with_name("schema.sql").read_text(encoding="utf-8"))
        self.db.execute("INSERT INTO companies(id,name) VALUES (?,?)", (1,"Example"))
    def tearDown(self):
        self.db.close()
    def device(self, peer="123456789", company=1, favorite=0):
        self.db.execute("INSERT INTO devices(company_id,name,peer_id,favorite) VALUES (?,?,?,?)",(company,"PC",peer,favorite))
    def test_insert(self):
        self.device()
        self.assertEqual(self.db.execute("SELECT peer_id FROM devices").fetchone()[0],"123456789")
    def test_duplicate_peer(self):
        self.device()
        with self.assertRaises(sqlite3.IntegrityError):
            self.device()
    def test_invalid_peer(self):
        for peer in ("123","123abc","12345678901234567"):
            with self.subTest(peer=peer), self.assertRaises(sqlite3.IntegrityError):
                self.device(peer)
    def test_foreign_key(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.device(company=99)
    def test_restrict_delete(self):
        self.device()
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("DELETE FROM companies WHERE id=1")
    def test_empty_name(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("INSERT INTO companies(name) VALUES (' ')")
    def test_favorite(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.device(favorite=2)
    def test_version(self):
        self.assertEqual(self.db.execute("PRAGMA user_version").fetchone()[0],1)

if __name__ == "__main__":
    unittest.main()
