import os
import tempfile
import unittest
from pathlib import Path
from repository import Repository
from vault import Vault

@unittest.skipUnless(os.name == "nt", "Windows DPAPI required")
class VaultTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.path = Path(self.temp.name) / "data.sqlite"
        self.repo = Repository(self.path)
        self.device = self.repo.save_device(self.repo.save_company("Test"), "PC", "123456789")
        self.vault = Vault(self.path)
    def tearDown(self):
        self.vault.close()
        self.repo.close()
        self.temp.cleanup()
    def test_save_replace_remove(self):
        self.assertFalse(self.vault.has(self.device))
        self.vault.save(self.device, "synthetic-one")
        self.assertEqual(self.vault.retrieve(self.device), "synthetic-one")
        self.vault.save(self.device, "synthetic-two")
        self.assertEqual(self.vault.retrieve(self.device), "synthetic-two")
        self.vault.remove(self.device)
        self.assertIsNone(self.vault.retrieve(self.device))
    def test_cascade(self):
        self.vault.save(self.device, "synthetic")
        self.repo.delete_device(self.device)
        self.assertFalse(self.vault.has(self.device))
    def test_encrypted_persistence(self):
        self.vault.save(self.device, "synthetic-secret")
        raw = self.vault.db.execute("SELECT ciphertext FROM device_credentials").fetchone()[0]
        self.assertNotIn(b"synthetic-secret", raw)
        other = Vault(self.path)
        try:
            self.assertEqual(other.retrieve(self.device), "synthetic-secret")
        finally:
            other.close()
