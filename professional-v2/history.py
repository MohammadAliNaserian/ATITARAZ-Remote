import sqlite3
from datetime import datetime, timezone

class History:
    def __init__(self, path):
        self.db = sqlite3.connect(path)
        self.db.row_factory = sqlite3.Row
        with self.db:
            self.db.execute("""CREATE TABLE IF NOT EXISTS connection_history (
                id INTEGER PRIMARY KEY,
                requested_at TEXT NOT NULL,
                company TEXT NOT NULL,
                device TEXT NOT NULL,
                peer_id TEXT NOT NULL,
                operator TEXT NOT NULL,
                state TEXT NOT NULL CHECK(state IN ('Requested','LaunchRequested','LaunchFailed')),
                notes TEXT NOT NULL DEFAULT ''
            )""")
    def record(self, company, device, peer_id, operator):
        with self.db:
            return self.db.execute("""INSERT INTO connection_history
                (requested_at,company,device,peer_id,operator,state)
                VALUES (?,?,?,?,?,'Requested')""",
                (datetime.now(timezone.utc).isoformat(),company,device,peer_id,operator)).lastrowid
    def outcome(self, request_id, state):
        if state not in ('LaunchRequested','LaunchFailed'):
            raise ValueError('Invalid launch outcome')
        with self.db:
            cur = self.db.execute("UPDATE connection_history SET state=? WHERE id=? AND state='Requested'",(state,request_id))
            if cur.rowcount != 1:
                raise KeyError(request_id)
    def note(self, request_id, notes):
        with self.db:
            if self.db.execute("UPDATE connection_history SET notes=? WHERE id=?",(notes,request_id)).rowcount != 1:
                raise KeyError(request_id)
    def recent(self, limit=500):
        return self.db.execute("SELECT * FROM connection_history ORDER BY id DESC LIMIT ?",(max(1,min(int(limit),5000)),)).fetchall()
    def close(self):
        self.db.close()
