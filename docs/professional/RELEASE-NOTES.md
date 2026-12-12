# DIAN EasyDesk Professional — Windows x64 development build

ATITARAZ · Native RustDesk engine and Flutter desktop UI. The Professional workflow sets DIAN_PROFESSIONAL=true during the Windows build. The native session windows, authentication and file transfer remain RustDesk features. The dashboard offers Persian and English, native preferences, reconnect, suggestions from recent peers and shortcuts to native peer tabs. Permanent passwords remain in Security settings.

Before deployment, verify the server public key for rd.lopen.ir with the operator. The workflow accepts the repository variable ATITARAZ_PUBLIC_KEY. Its presence does not establish trust. Existing local overrides can take precedence. No server changes are required by the UI. Address book and account sign-in are unavailable in this Professional preview. Remote session authentication is unchanged. Local favorites and recent sessions remain available independently.

Check SHA256.txt and BUILD-INFO.txt against the executable. Treat unsigned builds as internal previews. The portable packer extracts its runtime dependencies at launch. Test on a clean Windows profile before distribution.

Retain RustDesk copyright and AGPLv3 notices, LICENCE and the bundled Vazirmatn OFL. Provide recipients with corresponding source, submodule revisions and build scripts for the exact revision in BUILD-INFO.txt. Ensure recipients have access before distribution.

Professional now applies Vazirmatn and Segoe UI across the desktop theme, adds branded sections for peer lists, settings and file transfer, and uses a DIAN icon in Windows. The About screen preserves the RustDesk license notice. Website and Privacy Statement remain visible as inactive labels.

The main window starts maximized on the first visible launch after this update. Later launches use the saved frame. Both navigation menus now use a dark blue hover color. About displays the product name and retains the license and copyright notice.
