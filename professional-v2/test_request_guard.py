import unittest
from unittest.mock import patch
from engine import RequestGuard

class GuardTests(unittest.TestCase):
    @patch("engine.launch")
    @patch("engine.connection_command", side_effect=lambda path, peer, mode: ([path, {"remote": "--connect", "files": "--file-transfer"}[mode], peer.replace(" ", "")], "."))
    def test_distinct_and_duplicate(self, command, launch):
        now = [0]
        guard = RequestGuard(clock=lambda: now[0])
        self.assertTrue(guard.request("client.exe", "123456"))
        self.assertFalse(guard.request("client.exe", "123 456"))
        self.assertTrue(guard.request("client.exe", "654321"))
        now[0] = 5
        self.assertTrue(guard.request("client.exe", "123456"))
        self.assertEqual(launch.call_count, 3)

    @patch("engine.launch")
    @patch("engine.connection_command", side_effect=lambda path, peer, mode: ([path, {"remote": "--connect", "files": "--file-transfer"}[mode], peer], "."))
    def test_remote_and_file_requests_are_independent(self, command, launch):
        guard = RequestGuard(clock=lambda: 0)
        self.assertTrue(guard.request("client.exe", "123456"))
        self.assertTrue(guard.request("client.exe", "123456", "files"))
        self.assertFalse(guard.request("client.exe", "123456", "files"))
        self.assertFalse(guard.request("client.exe", "123456"))
        self.assertEqual(launch.call_count, 2)
        launch.assert_any_call("client.exe", "123456", "files")

    @patch("engine.launch", side_effect=[OSError("failed"), None])
    @patch("engine.connection_command", return_value=(["client.exe", "--connect", "123456"], "."))
    def test_failure_can_retry(self, command, launch):
        guard = RequestGuard(clock=lambda: 0)
        with self.assertRaises(OSError):
            guard.request("client.exe", "123456")
        self.assertTrue(guard.request("client.exe", "123456"))

    def test_panel_duplicate_does_not_create_history(self):
        # Exercise the actual nested GUI handler without opening a Tk window.
        import ast
        from pathlib import Path
        from types import SimpleNamespace
        from unittest.mock import Mock
        source = ast.parse(Path(__file__).with_name("app.py").read_text(encoding="utf-8"))
        handler = next(node for node in ast.walk(source)
                       if isinstance(node, ast.FunctionDef) and node.name == "connect")
        module = ast.fix_missing_locations(ast.Module(body=[handler], type_ignores=[]))
        history = Mock()
        guard = Mock()
        guard.request.return_value = False
        messagebox = Mock()
        messagebox.askyesno.return_value = True
        exe = Mock()
        exe.is_file.return_value = True
        exe.suffix = ".exe"
        namespace = dict(current_device=lambda: {"peer_id": "123456", "company_name": "C", "name": "PC"},
                         requests={}, Path=lambda _: exe, client=SimpleNamespace(get=lambda: "client.exe"),
                         messagebox=messagebox, root=None, tr=lambda s: s, language="en",
                         guard=guard, history=history)
        exec(compile(module, "app.py", "exec"), namespace)
        namespace["connect"]()
        history.record.assert_not_called()
        history.outcome.assert_not_called()
        messagebox.showinfo.assert_called_once()
