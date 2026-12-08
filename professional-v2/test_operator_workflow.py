import tempfile
import unittest
from pathlib import Path
from repository import Repository

class OperatorWorkflow(unittest.TestCase):
    def test_persian_records_persist_and_move(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "data.sqlite"
            repo = Repository(path)
            try:
                a = repo.save_company("شرکت آتی تراز")
                b = repo.save_company("شرکت دوم")
                d = repo.save_device(a, "سیستم حسابداری", "123 456 789", "یادداشت", True)
                self.assertEqual(repo.devices("حسابداری", a, True)[0]["id"], d)
                repo.save_device(b, "سرور مالی", "123456789", "ویرایش", True, d)
                self.assertEqual(len(repo.devices(company_id=a)), 0)
            finally:
                repo.close()
            repo = Repository(path)
            try:
                row = repo.devices("مالی", b, True)[0]
                self.assertEqual(row["notes"], "ویرایش")
                self.assertEqual(row["peer_id"], "123456789")
                self.assertTrue(repo.delete_device(d))
                self.assertTrue(repo.delete_company(b))
                self.assertEqual(len(repo.devices()), 0)
            finally:
                repo.close()

    def test_search_is_literal(self):
        with tempfile.TemporaryDirectory() as folder:
            repo = Repository(Path(folder) / "data.sqlite")
            try:
                a = repo.save_company("A")
                repo.save_device(a, "PC 100%", "123456")
                repo.save_device(a, "Other", "654321")
                self.assertEqual(len(repo.devices("%")), 1)
                self.assertEqual(len(repo.devices("' OR 1=1 --")), 0)
            finally:
                repo.close()
