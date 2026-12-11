from pathlib import Path
import re
import subprocess

def connection_command(client_path, peer_id, mode='remote'):
    flags = {'remote':'--connect','files':'--file-transfer'}
    if mode not in flags:
        raise ValueError('Unsupported connection mode.')
    peer = peer_id.strip().replace(" ", "")
    if not re.fullmatch(r"[0-9]{6,16}", peer):
        raise ValueError("Invalid numeric peer ID.")
    exe = Path(client_path).resolve()
    if not exe.is_file() or exe.suffix.lower() != ".exe":
        raise ValueError("Select a trusted full RustDesk executable.")
    return [str(exe), flags[mode], peer], str(exe.parent)

def launch(client_path, peer_id, mode="remote"):
    args, cwd = connection_command(client_path, peer_id, mode)
    subprocess.Popen(args, cwd=cwd, shell=False)
    return "LaunchRequested"


class RequestGuard:
    """Short duplicate-request suppression, not a session detector."""
    def __init__(self, clock=None, cooldown=5):
        import time
        self.clock = clock or time.monotonic
        self.cooldown = cooldown
        self.recent = {}

    def request(self, client_path, peer_id, mode='remote'):
        args, _ = connection_command(client_path, peer_id, mode)
        now = self.clock()
        self.recent = {key:stamp for key,stamp in self.recent.items()
                       if now - stamp < self.cooldown}
        key = (args[0], args[1], args[-1])
        if key in self.recent:
            return False
        if mode == 'remote':
            launch(client_path, peer_id)
        else:
            launch(client_path, peer_id, mode)
        self.recent[key] = now
        return True
