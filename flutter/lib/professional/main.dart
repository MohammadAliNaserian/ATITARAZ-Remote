import 'package:flutter/material.dart';
import 'professional_shell.dart';

/// Offline development entrypoint. Does not initialize the RustDesk engine.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProfessionalDevelopmentApp());
}

class ProfessionalDevelopmentApp extends StatefulWidget {
  const ProfessionalDevelopmentApp({
    super.key,
    this.persian = true,
    this.themeMode = ThemeMode.system,
  });

  final bool persian;
  final ThemeMode themeMode;

  @override
  State<ProfessionalDevelopmentApp> createState() => _ProfessionalDevelopmentAppState();
}

class _ProfessionalDevelopmentAppState extends State<ProfessionalDevelopmentApp> {
  late bool persian = widget.persian;
  late ThemeMode themeMode = widget.themeMode;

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
      home: ProfessionalShell(
        persian: persian,
        themeMode: themeMode,
        onLanguageChanged: (value) => setState(() => persian = value),
        onThemeChanged: (value) => setState(() => themeMode = value),
      ),
    );
  }
}
