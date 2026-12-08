# Professional outgoing connection acceptance gate

Baseline: Windows smoke workflow 48181378315 passed parsing and construction of seven form controls without opening the dialog or launching a client.

Use an authorized Windows 10/11 operator machine and an authorized Quick Support endpoint. Do not modify the Quick Support binary or branch.

1. Identify a trusted full outgoing-capable RustDesk executable; record version, SHA256 and provenance. Do not assume the incoming-only Quick Support executable supports outgoing connections.
2. Verify the full client's ID/relay server configuration and public key against the existing rd.lopen.ir deployment. Never record private keys or passwords.
3. Run ConnectionTest.ps1 as a normal user. Select the verified executable and enter the authorized endpoint's numeric ID.
4. Confirm the remote endpoint prompts for approval or the client prompts for credentials. Enter credentials only in the trusted client.
5. Confirm remote screen, authorized mouse and keyboard interaction, disconnect and reconnect.
6. Repeat with two authorized endpoints and verify independent sessions.
7. Record OS, client version/hash, pass/fail for each step, sanitized errors and date. Do not record remote IDs or credentials in public logs.

All runtime steps are NOT RUN as of this document. A process launch is not a successful connection. Do not package a release candidate until real session and subsequent product QA gates pass.
