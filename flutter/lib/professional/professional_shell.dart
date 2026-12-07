import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'company_management_page.dart';
import 'company_store.dart';
import 'device_store.dart';
import 'device_management_page.dart';
import 'professional_database.dart';
import 'session_history_page.dart';
import 'session_history_store.dart';

class ProfessionalShell extends StatefulWidget {
  const ProfessionalShell({super.key, this.persian = true, this.openDatabase, this.onLanguageChanged, this.onThemeChanged, this.themeMode = ThemeMode.system});
  final bool persian;
  final ValueChanged<bool>? onLanguageChanged;
  final ValueChanged<ThemeMode>? onThemeChanged;
  final ThemeMode themeMode;
  final Future<Database> Function()? openDatabase;

  @override
  State<ProfessionalShell> createState() => _ProfessionalShellState();
}

class _ProfessionalShellState extends State<ProfessionalShell> {
  int selected = 0;
  Future<Database>? _database;

  Future<Database> _openDatabase() =>
      _database ??= _openDatabaseWithRetry();

  Future<Database> _openDatabaseWithRetry() async {
    try {
      return await (widget.openDatabase ?? ProfessionalDatabase.openForCurrentUser)();
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  @override
  void dispose() {
    final pending = _database;
    _database = null;
    if (pending != null) {
      unawaited(_closeDatabase(pending));
    }
    super.dispose();
  }

  Future<void> _closeDatabase(Future<Database> pending) async {
    try {
      final database = await pending;
      await database.close();
    } catch (error, stack) {
      debugPrint('Professional database shutdown failed: $error');
      debugPrintStack(stackTrace: stack);
    }
  }

  String _newId() {
    final random = Random.secure();
    return List.generate(16, (_) => random.nextInt(256)
        .toRadixString(16).padLeft(2, '0')).join();
  }

  Widget _companies() => FutureBuilder<Database>(
    future: _openDatabase(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: TextButton(
          onPressed: () => setState(() { _database = null; }),
          child: Text(widget.persian ? 'خطا در باز کردن پایگاه داده؛ تلاش مجدد' : 'Database open failed; retry'),
        ));
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return ProfessionalCompanyManagementPage(
        store: ProfessionalCompanyStore(snapshot.data!), newId: _newId,
        persian: widget.persian,
      );
    },
  );
  Widget _devices(bool favoritesOnly) => FutureBuilder<Database>(
    future: _openDatabase(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: TextButton(
          onPressed: () => setState(() { _database = null; }),
          child: Text(widget.persian ? 'خطا در باز کردن پایگاه داده؛ تلاش مجدد' : 'Database open failed; retry'),
        ));
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return ProfessionalDeviceManagementPage(
        key: ValueKey(favoritesOnly),
        store: ProfessionalDeviceStore(snapshot.data!),
        companies: ProfessionalCompanyStore(snapshot.data!),
        newId: _newId,
        persian: widget.persian,
        favoritesOnly: favoritesOnly,
      );
    },
  );

  Widget _history() => FutureBuilder<Database>(
    future: _openDatabase(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: TextButton(
          onPressed: () => setState(() { _database = null; }),
          child: Text(widget.persian ? 'خطا در باز کردن پایگاه داده؛ تلاش مجدد' : 'Database open failed; retry'),
        ));
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return ProfessionalSessionHistoryPage(
        store: ProfessionalSessionHistoryStore(snapshot.data!),
        persian: widget.persian,
      );
    },
  );

  Future<List<int>> _dashboardCounts() async {
    final db = await _openDatabase();
    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        'SELECT (SELECT COUNT(*) FROM companies) AS companies, '
        '(SELECT COUNT(*) FROM devices) AS devices, '
        '(SELECT COUNT(*) FROM devices WHERE favorite = 1) AS favorites',
      );
      return ['companies', 'devices', 'favorites']
          .map((key) => rows.single[key] as int).toList();
    });
  }

  Widget _dashboard() => FutureBuilder<List<int>>(
    future: _dashboardCounts(),
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError || !snapshot.hasData) {
        return Center(child: TextButton(
          onPressed: () => setState(() {}),
          child: Text(widget.persian ? 'خطا در بارگذاری؛ تلاش مجدد' : 'Load failed; retry'),
        ));
      }
      final counts = snapshot.data!;
      final labels = widget.persian ? fa : en;
      const destinations = [2, 1, 3];
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(labels[0], style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12, runSpacing: 12,
            children: List.generate(3, (i) => SizedBox(
              width: 200,
              child: Card(child: ListTile(
                leading: Icon(icons[destinations[i]]),
                title: Text(labels[destinations[i]]),
                subtitle: Text(counts[i].toString()),
                onTap: () => setState(() => selected = destinations[i]),
              )),
            )),
          ),
          const SizedBox(height: 24),
          Text(widget.persian ? 'موتور ارتباطی هنوز تأیید نشده است.' : 'Remote engine not validated.'),
        ],
      );
    },
  );

  Widget _settings() => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text(widget.persian ? 'تنظیمات' : 'Settings',
          style: Theme.of(context).textTheme.headlineMedium),
      SwitchListTile(
        title: Text(widget.persian ? 'زبان فارسی' : 'Persian language'),
        value: widget.persian,
        onChanged: widget.onLanguageChanged,
      ),
      ListTile(
        title: Text(widget.persian ? 'ظاهر' : 'Appearance'),
        trailing: DropdownButton<ThemeMode>(
          value: widget.themeMode,
          onChanged: widget.onThemeChanged == null ? null : (value) {
            if (value != null) widget.onThemeChanged!(value);
          },
          items: [
            DropdownMenuItem(value: ThemeMode.system, child: Text(widget.persian ? 'سیستم' : 'System')),
            DropdownMenuItem(value: ThemeMode.light, child: Text(widget.persian ? 'روشن' : 'Light')),
            DropdownMenuItem(value: ThemeMode.dark, child: Text(widget.persian ? 'تاریک' : 'Dark')),
          ],
        ),
      ),
      Text(widget.persian ? 'تنظیمات این نسخه موقت هستند؛ موتور ارتباطی غیرفعال است.' : 'Settings are temporary in this build; remote engine is disabled.'),
    ],
  );

  static const en = ['Dashboard', 'Devices', 'Companies', 'Favorites', 'History', 'File transfer', 'Settings'];
  static const fa = ['داشبورد', 'سیستم‌ها', 'شرکت‌ها', 'علاقه‌مندی‌ها', 'تاریخچه', 'انتقال فایل', 'تنظیمات'];
  static const icons = [Icons.dashboard_outlined, Icons.computer, Icons.business, Icons.star_outline, Icons.history, Icons.folder_open, Icons.settings_outlined];

  @override
  Widget build(BuildContext context) {
    final labels = widget.persian ? fa : en;
    return Directionality(
      textDirection: widget.persian ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: const Text('DIAN EasyDesk Professional')),
        body: Row(children: [
          NavigationRail(
            selectedIndex: selected,
            onDestinationSelected: (index) => setState(() => selected = index),
            labelType: NavigationRailLabelType.all,
            destinations: List.generate(labels.length, (i) => NavigationRailDestination(icon: Icon(icons[i]), label: Text(labels[i]))),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: selected == 0 ? _dashboard() : selected == 2 ? _companies() : selected == 1 || selected == 3 ? _devices(selected == 3) : selected == 4 ? _history() : selected == 6 ? _settings() : Center(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(labels[selected], style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(widget.persian ? 'نسخه توسعه داخلی؛ موتور ارتباطی هنوز تأیید نشده است.' : 'Internal development; remote engine not validated.'),
            ],
          ))),
        ]),
      ),
    );
  }
}
