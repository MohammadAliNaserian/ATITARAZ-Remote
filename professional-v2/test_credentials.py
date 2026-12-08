import os
import unittest
from credentials import protect, unprotect

@unittest.skipUnless(os.name == "nt", "Windows DPAPI required")
class CredentialTests(unittest.TestCase):
    def test_roundtrip(self):
        secret = "Synthetic-test-رمز-123"
        cipher = protect(secret)
        self.assertIsInstance(cipher, bytes)
        self.assertNotIn(secret.encode("utf-8"), cipher)
        self.assertEqual(unprotect(cipher), secret)
    def test_tamper(self):
        cipher = bytearray(protect("synthetic-test"))
        cipher[-1] ^= 1
        with self.assertRaises(OSError):
            unprotect(bytes(cipher))
    def test_empty(self):
        with self.assertRaises(ValueError):
            protect("")
    def test_invalid_blob(self):
        with self.assertRaises(OSError):
            unprotect(b"invalid")
