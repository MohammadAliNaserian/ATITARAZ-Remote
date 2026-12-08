import sqlite3
from pathlib import Path

class Repository:
    def __init__(self, path):
        self.db = sqlite3.connect(path)
        self.db.row_factory = sqlite3.Row
        try:
            self.db.execute("PRAGMA foreign_keys=ON")
            version = self.db.execute("PRAGMA user_version").fetchone()[0]
            if version == 0:
                self.db.executescript(Path(__file__).with_name("schema.sql").read_text(encoding="utf-8"))
            elif version != 1:
                raise ValueError("Unsupported database version")
        except Exception:
            self.db.close()
            raise

    def close(self):
        self.db.close()

    def save_company(self, name, notes="", company_id=None):
        with self.db:
            if company_id is None:
                return self.db.execute("INSERT INTO companies(name,notes) VALUES (?,?)",(name.strip(),notes)).lastrowid
            cur = self.db.execute("UPDATE companies SET name=?,notes=? WHERE id=?",(name.strip(),notes,company_id))
            if cur.rowcount != 1:
                raise KeyError(company_id)
            return company_id

    def save_device(self, company_id, name, peer_id, notes="", favorite=False, device_id=None):
        values = (company_id,name.strip(),peer_id.strip().replace(" ",""),notes,int(favorite))
        with self.db:
            if device_id is None:
                return self.db.execute("INSERT INTO devices(company_id,name,peer_id,notes,favorite) VALUES (?,?,?,?,?)",values).lastrowid
            cur = self.db.execute("UPDATE devices SET company_id=?,name=?,peer_id=?,notes=?,favorite=? WHERE id=?",values+(device_id,))
            if cur.rowcount != 1:
                raise KeyError(device_id)
            return device_id

    def companies(self, query=""):
        return self.db.execute("SELECT * FROM companies WHERE instr(lower(name),lower(?))>0 OR ?='' ORDER BY name",(query,query)).fetchall()

    def devices(self, query="", company_id=None, favorites_only=False):
        return self.db.execute("""SELECT d.*,c.name AS company_name FROM devices d JOIN companies c ON c.id=d.company_id
        WHERE (? IS NULL OR d.company_id=?) AND (?=0 OR d.favorite=1)
        AND (?='' OR instr(lower(d.name),lower(?))>0 OR instr(d.peer_id,?)>0 OR instr(lower(c.name),lower(?))>0)
        ORDER BY c.name,d.name""",(company_id,company_id,int(favorites_only),query,query,query,query)).fetchall()

    def delete_company(self, company_id):
        with self.db:
            return self.db.execute("DELETE FROM companies WHERE id=?",(company_id,)).rowcount == 1

    def delete_device(self, device_id):
        with self.db:
            return self.db.execute("DELETE FROM devices WHERE id=?",(device_id,)).rowcount == 1
