import 'package:flutter/material.dart';
import 'company_store.dart';
import 'device_store.dart';

/// Local metadata only; does not initiate remote connections.
class ProfessionalDeviceManagementPage extends StatefulWidget {
  const ProfessionalDeviceManagementPage({
    super.key,
    required this.store,
    required this.companies,
    required this.newId,
    required this.persian,
    this.favoritesOnly = false,
  });
  final ProfessionalDeviceStore store;
  final ProfessionalCompanyStore companies;
  final String Function() newId;
  final bool persian;
  final bool favoritesOnly;

  @override
  State<ProfessionalDeviceManagementPage> createState() =>
      _ProfessionalDeviceManagementPageState();
}

class _ProfessionalDeviceManagementPageState
    extends State<ProfessionalDeviceManagementPage> {
  String search = '';
  String? company;
  bool busy = false;
  late Future<List<Map<String, Object?>>> rows;
  late Future<List<Map<String, Object?>>> companies;

  String tr(String fa, String en) => widget.persian ? fa : en;

  @override
  void initState() {
    super.initState();
    companies = widget.companies.list();
    rows = load();
  }

  Future<List<Map<String, Object?>>> load() => widget.store.list(
      companyId: company, search: search, favoritesOnly: widget.favoritesOnly);

  void refresh() {
    setState(() {
      rows = load();
    });
  }

  Future<void> mutate(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('عملیات انجام نشد؛ اطلاعات را بررسی کنید.',
              'Operation failed; check the information.')),
        ));
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          rows = load();
        });
      }
    }
  }

  Future<void> edit(List<Map<String, Object?>> choices,
      [Map<String, Object?>? row]) async {
    if (choices.isEmpty || busy) return;
    String selected = company ?? choices.first['id'] as String;
    String name = row?['name'] as String? ?? '';
    String remote = '';
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(row == null ? tr('دستگاه جدید', 'New device') :
              tr('ویرایش نام', 'Rename device')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            if (row == null) ...[
              DropdownButton<String>(
                isExpanded: true,
                value: selected,
                items: choices.map((c) => DropdownMenuItem(
                  value: c['id'] as String, child: Text(c['name'] as String),
                )).toList(),
                onChanged: (v) => update(() => selected = v!),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: tr('شناسه اتصال', 'Remote ID')),
                onChanged: (v) => remote = v,
              ),
            ],
            TextFormField(
              initialValue: name,
              decoration: InputDecoration(labelText: tr('نام دستگاه', 'Device name')),
              onChanged: (v) => name = v,
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false),
                child: Text(tr('انصراف', 'Cancel'))),
            TextButton(onPressed: () => Navigator.pop(context, true),
                child: Text(tr('ذخیره', 'Save'))),
          ],
        ),
      ),
    );
    if (!mounted || accepted != true) return;
    await mutate(() async {
      if (row == null) {
        await widget.store.add(widget.newId(), selected, remote, name);
      } else if (!await widget.store.rename(row['id'] as String, name)) {
        throw StateError('Device not found');
      }
    });
  }

  Future<void> remove(Map<String, Object?> row) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('حذف دستگاه؟', 'Remove device?')),
        content: Text(row['name'] as String),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text(tr('انصراف', 'Cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text(tr('حذف', 'Remove'))),
        ],
      ),
    );
    if (!mounted || accepted != true) return;
    await mutate(() async {
      if (!await widget.store.remove(row['id'] as String)) {
        throw StateError('Device missing or protected by credential reference');
      }
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, Object?>>>(
    future: companies,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: TextButton(
          onPressed: () {
            setState(() {
              companies = widget.companies.list();
            });
          },
          child: Text(tr('تلاش مجدد', 'Retry')),
        ));
      }
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final choices = snapshot.data!;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text(tr('موتور ارتباطی هنوز تأیید نشده است.', 'Remote engine not validated.')),
          Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(width: 220, child: TextField(
                decoration: InputDecoration(labelText: tr('جستجو', 'Search')),
                onChanged: (v) { search = v; refresh(); },
              )),
              DropdownButton<String>(
                value: company,
                hint: Text(tr('همه شرکت‌ها', 'All companies')),
                items: [
                  DropdownMenuItem<String>(child: Text(tr('همه شرکت‌ها', 'All companies'))),
                  ...choices.map((c) => DropdownMenuItem(
                    value: c['id'] as String, child: Text(c['name'] as String),
                  )),
                ],
                onChanged: (v) { company = v; refresh(); },
              ),
              if (!widget.favoritesOnly)
                ElevatedButton.icon(
                  onPressed: busy || choices.isEmpty ? null : () => edit(choices),
                  icon: const Icon(Icons.add),
                  label: Text(tr('دستگاه جدید', 'New device')),
                ),
            ],
          ),
          if (choices.isEmpty) Text(tr('ابتدا یک شرکت ثبت کنید.', 'Create a company first.')),
          Expanded(child: FutureBuilder<List<Map<String, Object?>>>(
            future: rows,
            builder: (context, result) {
              if (result.hasError) {
                return Center(child: TextButton(
                  onPressed: refresh, child: Text(tr('تلاش مجدد', 'Retry')),
                ));
              }
              if (result.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final devices = result.data ?? [];
              if (devices.isEmpty) {
                return Center(child: Text(tr('دستگاهی یافت نشد.', 'No devices found.')));
              }
              return ListView.builder(
                itemCount: devices.length,
                itemBuilder: (context, i) {
                  final row = devices[i];
                  final favorite = row['favorite'] == 1;
                  return ListTile(
                    title: Text(row['name'] as String),
                    subtitle: Text('${row['company_name']} · ${row['remote_id']}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        tooltip: tr('علاقه‌مندی', 'Favorite'),
                        icon: Icon(favorite ? Icons.star : Icons.star_border),
                        onPressed: busy ? null : () => mutate(() async {
                          if (!await widget.store.setFavorite(row['id'] as String, !favorite)) {
                            throw StateError('Device not found');
                          }
                        }),
                      ),
                      IconButton(tooltip: tr('ویرایش', 'Rename'), icon: const Icon(Icons.edit),
                        onPressed: busy ? null : () => edit(choices, row)),
                      IconButton(tooltip: tr('حذف', 'Remove'), icon: const Icon(Icons.delete_outline),
                        onPressed: busy ? null : () => remove(row)),
                    ]),
                  );
                },
              );
            },
          )),
        ]),
      );
    },
  );
}
