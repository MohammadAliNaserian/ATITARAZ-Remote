-- DIAN Professional local database, migration 001.
-- Execute transactionally on a per-Windows-user database.
CREATE TABLE companies (
 id TEXT PRIMARY KEY NOT NULL,
 name TEXT NOT NULL CHECK(length(trim(name)) > 0),
 created_at TEXT NOT NULL
);
CREATE TABLE devices (
 id TEXT PRIMARY KEY NOT NULL,
 company_id TEXT NOT NULL REFERENCES companies(id) ON DELETE RESTRICT,
 remote_id TEXT NOT NULL CHECK(length(trim(remote_id)) > 0),
 name TEXT NOT NULL CHECK(length(trim(name)) > 0),
 favorite INTEGER NOT NULL DEFAULT 0 CHECK(favorite IN (0,1)),
 credential_ref TEXT,
 UNIQUE(company_id, remote_id)
);
CREATE TABLE sessions (
 id TEXT PRIMARY KEY NOT NULL,
 device_id TEXT REFERENCES devices(id) ON DELETE SET NULL,
 remote_id TEXT NOT NULL,
 started_at TEXT NOT NULL,
 ended_at TEXT,
 outcome TEXT NOT NULL CHECK(outcome IN ('connecting','connected','ended','failed','cancelled')),
 notes TEXT NOT NULL DEFAULT ''
);
CREATE INDEX sessions_device_started ON sessions(device_id, started_at);
CREATE INDEX devices_company ON devices(company_id);
