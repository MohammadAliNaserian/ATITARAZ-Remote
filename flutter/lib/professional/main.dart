import 'package:flutter/material.dart';
import 'professional_shell.dart';
import 'professional_database.dart';
import 'settings_store.dart';

/// Offline development entrypoint. Does not initialize the RustDesk engine.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final db = await ProfessionalDatabase.openForCurrentUser();
    try {
      final store = ProfessionalSettingsStore(db);
      final preferences = await store.load();
      runApp(ProfessionalDevelopmentApp(
        persian: preferences.persian,
        themeMode: preferences.themeMode,
        settingsStore: store,
      ));
    } catch (_) {
      // Startup failed before ownership could pass to the running app.
      try {
        await db.close();
      } catch (closeError) {
        debugPrint('Professional database cleanup failed: ${closeError.runtimeType}');
      }
      rethrow;
    }
  } catch (error) {
    runApp(MaterialApp(home: Scaffold(body: Center(
      child: Text('بارگذاری تنظیمات ناموفق بود. برنامه را دوباره اجرا کنید.\nUnable to load local settings. Restart to retry.'),
    ))));
  }
}

class ProfessionalDevelopmentApp extends StatefulWidget {
  const ProfessionalDevelopmentApp({
    super.key,
    this.persian = true,
    this.themeMode = ThemeMode.system,
    this.settingsStore,
  });

  final bool persian;
  final ThemeMode themeMode;
  final ProfessionalSettingsStore? settingsStore;

  @override
  State<ProfessionalDevelopmentApp> createState() => _ProfessionalDevelopmentAppState();
}

class _ProfessionalDevelopmentAppState extends State<ProfessionalDevelopmentApp> {
  late bool persian = widget.persian;
  late ThemeMode themeMode = widget.themeMode;

  Future<void> pendingSave = Future<void>.value();
  bool saveFailed = false;

  void savePreferences() {
    final store = widget.settingsStore;
    if (store == null) return;
    final preferences = ProfessionalPreferences(
      persian: persian, themeMode: themeMode,
    );
    pendingSave = pendingSave.then((_) async {
      try {
        await store.save(preferences);
        if (mounted) setState(() => saveFailed = false);
      } catch (_) {
        if (mounted) setState(() => saveFailed = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DIAN EasyDesk Professional',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F70)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087F70),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: themeMode,
      home: Column(children: [
        if (saveFailed) Material(child: Text(persian
            ? 'ذخیره تنظیمات ناموفق بود.'
            : 'Settings could not be saved.')),
        Expanded(child: ProfessionalShell(
        persian: persian,
        themeMode: themeMode,
        onLanguageChanged: (value) {
          setState(() => persian = value);
          savePreferences();
        },
        onThemeChanged: (value) {
          setState(() => themeMode = value);
          savePreferences();
        },
      )),
      ]),
    );
  }
}
