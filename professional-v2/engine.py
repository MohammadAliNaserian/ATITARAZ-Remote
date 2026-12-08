from pathlib import Path
import re
import subprocess

def connection_command(client_path, peer_id):
    peer = peer_id.strip().replace(" ", "")
    if not re.fullmatch(r"[0-9]{6,16}", peer):
        raise ValueError("Invalid numeric peer ID.")
    exe = Path(client_path).resolve()
    if not exe.is_file() or exe.suffix.lower() != ".exe":
        raise ValueError("Select a trusted full RustDesk executable.")
    return [str(exe), "--connect", peer], str(exe.parent)

def launch(client_path, peer_id):
    args, cwd = connection_command(client_path, peer_id)
    subprocess.Popen(args, cwd=cwd, shell=False)
    return "LaunchRequested"


class RequestGuard:
    """Short duplicate-request suppression, not a session detector."""
    def __init__(self, clock=None, cooldown=5):
        import time
        self.clock = clock or time.monotonic
        self.cooldown = cooldown
        self.recent = {}

    def request(self, client_path, peer_id):
        args, _ = connection_command(client_path, peer_id)
        now = self.clock()
        self.recent = {key:stamp for key,stamp in self.recent.items()
                       if now - stamp < self.cooldown}
        key = args[-1]
        if key in self.recent:
            return False
        launch(client_path, peer_id)
        self.recent[key] = now
        return True
