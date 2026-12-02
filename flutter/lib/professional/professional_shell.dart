import 'package:flutter/material.dart';

class ProfessionalShell extends StatefulWidget {
  const ProfessionalShell({super.key, this.persian = true});
  final bool persian;

  @override
  State<ProfessionalShell> createState() => _ProfessionalShellState();
}

class _ProfessionalShellState extends State<ProfessionalShell> {
  int selected = 0;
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
          Expanded(child: Center(child: Column(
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
