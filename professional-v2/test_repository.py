import sqlite3
import tempfile
import unittest
from pathlib import Path
from repository import Repository

class RepositoryTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.path = Path(self.temp.name) / "test.sqlite"
        self.repo = Repository(self.path)
        self.company = self.repo.save_company("Example")
    def tearDown(self):
        self.repo.close()
        self.temp.cleanup()
    def test_company_crud(self):
        self.repo.save_company("Updated", "note", self.company)
        self.assertEqual(self.repo.companies("Updated")[0]["notes"], "note")
        self.assertTrue(self.repo.delete_company(self.company))
        self.assertFalse(self.repo.companies())
    def test_device_crud(self):
        device = self.repo.save_device(self.company, "PC", "123 456 789")
        self.repo.save_device(self.company, "Laptop", "123456789", favorite=True, device_id=device)
        self.assertEqual(self.repo.devices("Laptop", favorites_only=True)[0]["id"], device)
        self.assertTrue(self.repo.delete_device(device))
        self.assertFalse(self.repo.devices())
    def test_duplicate_and_restrict(self):
        self.repo.save_device(self.company, "PC", "123456789")
        with self.assertRaises(sqlite3.IntegrityError):
            self.repo.save_device(self.company, "Other", "123456789")
        with self.assertRaises(sqlite3.IntegrityError):
            self.repo.delete_company(self.company)
        self.assertEqual(len(self.repo.devices()), 1)
    def test_persistence(self):
        self.repo.save_device(self.company, "PC", "123456789")
        other = Repository(self.path)
        try:
            self.assertEqual(other.devices()[0]["peer_id"], "123456789")
        finally:
            other.close()
    def test_missing_update(self):
        with self.assertRaises(KeyError):
            self.repo.save_company("Missing", company_id=999)
    def test_company_filter(self):
        other = self.repo.save_company("Other")
        self.repo.save_device(self.company, "PC", "123456789")
        self.repo.save_device(other, "PC", "987654321")
        self.assertEqual(len(self.repo.devices(company_id=other)), 1)
        self.assertEqual(len(self.repo.devices("Example")), 1)

if __name__ == "__main__":
    unittest.main()
