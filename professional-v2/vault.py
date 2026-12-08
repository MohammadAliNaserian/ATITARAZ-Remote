import sqlite3
from credentials import protect, unprotect

class Vault:
    def __init__(self, path):
        self.db = sqlite3.connect(path)
        self.db.execute("PRAGMA foreign_keys=ON")
        with self.db:
            self.db.execute("""CREATE TABLE IF NOT EXISTS device_credentials (
                device_id INTEGER PRIMARY KEY REFERENCES devices(id) ON DELETE CASCADE,
                ciphertext BLOB NOT NULL
            )""")
    def save(self, device_id, password):
        encrypted = protect(password)
        with self.db:
            self.db.execute("""INSERT INTO device_credentials(device_id,ciphertext) VALUES (?,?)
                ON CONFLICT(device_id) DO UPDATE SET ciphertext=excluded.ciphertext""",
                (device_id, encrypted))
    def has(self, device_id):
        return self.db.execute("SELECT 1 FROM device_credentials WHERE device_id=?", (device_id,)).fetchone() is not None
    def retrieve(self, device_id):
        row = self.db.execute("SELECT ciphertext FROM device_credentials WHERE device_id=?", (device_id,)).fetchone()
        return unprotect(row[0]) if row else None
    def remove(self, device_id):
        with self.db:
            self.db.execute("DELETE FROM device_credentials WHERE device_id=?", (device_id,))
    def close(self):
        self.db.close()
