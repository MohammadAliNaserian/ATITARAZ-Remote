import unittest
from unittest.mock import patch
from engine import RequestGuard

class GuardTests(unittest.TestCase):
    @patch("engine.launch")
    @patch("engine.connection_command", side_effect=lambda path, peer: ([path, "--connect", peer.replace(" ", "")], "."))
    def test_distinct_and_duplicate(self, command, launch):
        now = [0]
        guard = RequestGuard(clock=lambda: now[0])
        self.assertTrue(guard.request("client.exe", "123456"))
        self.assertFalse(guard.request("client.exe", "123 456"))
        self.assertTrue(guard.request("client.exe", "654321"))
        now[0] = 5
        self.assertTrue(guard.request("client.exe", "123456"))
        self.assertEqual(launch.call_count, 3)

    @patch("engine.launch", side_effect=[OSError("failed"), None])
    @patch("engine.connection_command", return_value=(["client.exe", "--connect", "123456"], "."))
    def test_failure_can_retry(self, command, launch):
        guard = RequestGuard(clock=lambda: 0)
        with self.assertRaises(OSError):
            guard.request("client.exe", "123456")
        self.assertTrue(guard.request("client.exe", "123456"))
