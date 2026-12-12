# Development verification

Linux, Flutter 3.24.5, Dart 3.5.4. Generated Dart bridge from GitHub Actions run 48873875370, artifact 16569566342, SHA256 cc1abcab0869a71ab085acccba19acbb9daa1e773f44cfc560a624c9a1be93d9.

23 tests passed locally with flutter test --no-pub test/id_formatter_test.dart test/autocomplete_peer_merge_test.dart test/professional_dashboard_test.dart test/professional_id_test.dart test/account_password_login_test.dart test/peer_card_menu_semantics_test.dart test/server_settings_dialog_test.dart. Six cover ID formatting, two cover upstream autocomplete merging and updates, four cover the dashboard shell, three cover localized IDs and routing, and eight cover login, menus and server settings. These tests do not exercise live FFI calls or a Windows window.

Windows acceptance is pending. On Windows 10 and 11 x64 verify portable extraction, launch, service state changes, temporary password rotation, policy restrictions, language and theme persistence, native settings and window controls. With authorized test peers verify direct and relay authentication, concurrent sessions, clipboard, keyboard, display selection, reconnect and file checksums. Verify the trusted public key first. Check Authenticode and the SHA256 of each artifact separately.

## Professional dashboard regression suite

The updated Linux suite passed 71 tests including the 23 above and 48 ProfessionalHome cases. The matrix covers 1280 × 814, 1024 × 600 and 800 × 600 client areas, Persian and English, light and dark themes and 100%, 125%, 150% and 200% text scaling. Tests cover credential masking after rotation and rendering a known session date. The test binding supplies synthetic data. Text scaling does not validate Windows display scaling. Windows CI runs the 59 Professional-specific cases and saves four Flutter widget renders in Professional-widget-QC. Segoe UI is loaded on Windows. The Linux tests use Vazirmatn as a substitute. See the job log for actual Windows results.

## Startup checks

The updated local suite passed 75 tests with both build defines. The four additional tests cover startup policy, migration from the narrow 400 × 700 window, preservation of maximized windows and work-area limits. Check the separate professional-offline-smoke job for actual Windows launch results. It requires an ephemeral Windows host with active firewall profiles and blocks inbound and outbound traffic for both executables before launch. The reference capture deliberately obscures credentials. A successful build alone does not establish a successful launch or a live session.

## Internal pages

79 local tests passed with Professional enabled. Four About tests exercise Persian and English in both themes and verify that the two disabled entries do not navigate. Windows CI runs the 63 Professional tests and collects eight renders. The widget suite uses test data and the separate smoke job runs the packaged executable offline. Live session and file transfer acceptance remain pending.

## Navigation and startup update

All 63 Professional tests passed locally after the UI changes. They include pointer hover on the dashboard, both address book shortcuts, About branding and horizontal card bounds. The Windows smoke job now checks the maximized state before restoring the window for capture.
