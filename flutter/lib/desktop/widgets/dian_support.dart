import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../dian_link.dart';
import '../dian_registry.dart';

class DianSupport extends StatefulWidget {
  const DianSupport({super.key, required this.fa});
  final bool fa;
  @override
  State<DianSupport> createState() => _DianSupportState();
}

class _DianSupportState extends State<DianSupport> with WidgetsBindingObserver {
  DianRegistry? registration;
  DianRegistration? status;
  String tr(String fa, String en) => widget.fa ? fa : en;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    readStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(readStatus);
  }

  void readStatus() {
    try {
      registration = DianRegistry.current();
      status = registration?.inspect();
    } catch (e) {
      status = null;
      debugPrint('DIAN registry read failed: ${e.runtimeType}');
    }
  }

  Future<void> run(bool? enable) async {
    try {
      final reg = registration!;
      if (enable == null) {
        if (reg.inspect() != DianRegistration.active ||
            !await launchUrl(Uri.parse(dianTestLink),
                mode: LaunchMode.externalApplication)) {
          throw StateError('Cannot open test link');
        }
      } else {
        reg.setEnabled(enable);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(tr(
                'اجرای عملیات ممکن نشد. مسیر فایل و مجوز ثبت را بررسی کنید.',
                'Operation failed. Check the executable and registration permissions.'))));
    } finally {
      if (mounted) setState(readStatus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      DianRegistration.disabled => tr('غیرفعال', 'Disabled'),
      DianRegistration.active => tr('فعال', 'Enabled'),
      DianRegistration.moved => tr('مسیر یا تنظیمات ثبت تغییر کرده است',
          'Registration or file path has changed'),
      DianRegistration.conflict => tr('پروتکل در اختیار برنامه دیگری است',
          'Another application owns this protocol'),
      null => tr('فایل Portable یا رجیستری در دسترس نیست',
          'Portable executable or registry unavailable')
    };
    return Padding(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(tr(
              'لینک‌های dian:// می‌توانند از هر سایتی باز شوند. فقط درخواست‌های مورد اعتماد را تأیید کنید.',
              'Any site can request a dian:// link. Only approve trusted requests.')),
          if (registration != null)
            SelectableText(registration!.executable,
                textDirection: TextDirection.ltr),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (status == DianRegistration.disabled ||
                status == DianRegistration.moved)
              FilledButton(
                  onPressed: () => run(true),
                  child: Text(status == DianRegistration.moved
                      ? tr('ثبت مجدد', 'Register again')
                      : tr('فعال‌سازی', 'Enable'))),
            if (status == DianRegistration.active ||
                status == DianRegistration.moved)
              OutlinedButton(
                  onPressed: () => run(false),
                  child: Text(tr('غیرفعال‌سازی', 'Disable'))),
            OutlinedButton.icon(
                onPressed:
                    status == DianRegistration.active ? () => run(null) : null,
                icon: const Icon(Icons.link),
                label: Text(tr('تست پروتکل', 'Test protocol'))),
          ])
        ]));
  }
}
