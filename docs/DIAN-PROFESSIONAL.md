# DIAN EasyDesk Professional 1.0.0

Approved UI baseline: interactive demo 1.1; navy/emerald, Persian/English, light/dark, Vazirmatn (bundle licensed font), Segoe UI, monospace IDs.

## Requirements
Windows 10/11 x64 portable; many technicians; local per-user database with future synchronization; company-only grouping; optional secure saved credentials or prompt each connection; tabs and separate session windows; Windows identity; automatic session history with notes; optional incoming access (default off); existing rd.lopen.ir server. Dashboard, devices, companies, favorites, history, file transfer and settings. No web product.

## Development gates
1. Inspect upstream full-client features and Quick Support overrides; do not inherit incoming-only restriction in Professional. Verify server public key and authorized test endpoints.
2. Prove outgoing connection, concurrent sessions, presence and reusable native build before full UI integration.
3. Separate UI, application services, data and remote-engine adapter. Use SQLite with stable identifiers and migrations; Windows protected credential storage; never embed secrets. Windows identity is not centralized authorization.
4. Run formatting, analysis, unit/widget tests, integration tests and Windows smoke tests before packaging. Use incremental native builds and Flutter debug hot reload where available. Keep full release builds manually gated; never modify Quick Support branch.
5. Release only after evidence for window close, DPI, fonts, persistence, real sessions, file transfer, security, icon, portable launch and download integrity. Record untested items; do not equate compilation with runtime success. Review AGPL obligations.

User receives consolidated release candidates rather than every internal build. Target at most three user-facing EXEs, not a guarantee. No runtime test or implementation is claimed by this document.

## Parallel development (approved 2026-12-02)
UI and local data implementation may proceed independently of engine validation, using an explicitly disconnected adapter. Gate 2 still blocks real engine integration and release, not independent development. Keep the Professional modules isolated from Quick Support. Use Flutter-only tests and SQLite migration tests without rebuilding Rust; do not simulate successful connections or store plaintext credentials. Native build reuse requires a verified compatible artifact. Track actual tests separately from planned tests.
