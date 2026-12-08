PRAGMA foreign_keys = ON;
BEGIN;
CREATE TABLE IF NOT EXISTS companies (
 id INTEGER PRIMARY KEY,
 name TEXT NOT NULL COLLATE NOCASE UNIQUE CHECK(length(trim(name)) > 0),
 notes TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS devices (
 id INTEGER PRIMARY KEY,
 company_id INTEGER NOT NULL REFERENCES companies(id) ON DELETE RESTRICT,
 name TEXT NOT NULL CHECK(length(trim(name)) > 0),
 peer_id TEXT NOT NULL UNIQUE CHECK(length(peer_id) BETWEEN 6 AND 16 AND peer_id NOT GLOB '*[^0-9]*'),
 notes TEXT NOT NULL DEFAULT '',
 favorite INTEGER NOT NULL DEFAULT 0 CHECK(favorite IN (0,1))
);
CREATE INDEX IF NOT EXISTS idx_devices_company ON devices(company_id);
PRAGMA user_version = 1;
COMMIT;
