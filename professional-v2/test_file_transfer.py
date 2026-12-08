import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from engine import connection_command, launch

class FileTransferTests(unittest.TestCase):
    def test_file_transfer(self):
        with tempfile.TemporaryDirectory() as folder:
            exe = Path(folder) / "client.exe"
            exe.touch()
            args, cwd = connection_command(str(exe), "123456789", "files")
            self.assertEqual(args, [str(exe.resolve()), "--file-transfer", "123456789"])
            with patch("engine.subprocess.Popen") as popen:
                self.assertEqual(launch(str(exe), "123456789", "files"), "LaunchRequested")
                popen.assert_called_once_with(args, cwd=cwd, shell=False)
            with self.assertRaises(ValueError):
                connection_command(str(exe), "123456789", "unknown")
