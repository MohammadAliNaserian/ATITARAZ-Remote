import 'package:flutter/material.dart';
import 'session_history_store.dart';

/// Displays persisted records only; does not initiate or simulate sessions.
class ProfessionalSessionHistoryPage extends StatefulWidget {
  const ProfessionalSessionHistoryPage({
    super.key,
    required this.store,
    this.persian = true,
  });

  final ProfessionalSessionHistoryStore store;
  final bool persian;

  @override
  State<ProfessionalSessionHistoryPage> createState() =>
      _ProfessionalSessionHistoryPageState();
}

class _ProfessionalSessionHistoryPageState
    extends State<ProfessionalSessionHistoryPage> {
  static const _pageSize = 50;
  final _filter = TextEditingController();
  String? _deviceId;
  int _offset = 0;
  bool _saving = false;
  late Future<List<Map<String, Object?>>> _rows;

  String tr(String fa, String en) => widget.persian ? fa : en;

  @override
  void initState() {
    super.initState();
    _rows = _load();
  }

  Future<List<Map<String, Object?>>> _load() => widget.store.list(
        deviceId: _deviceId,
        limit: _pageSize + 1,
        offset: _offset,
      );

  void _reload(int offset) {
    setState(() {
      _offset = offset;
      _rows = _load();
    });
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  Future<void> _edit(Map<String, Object?> row) async {
    final controller = TextEditingController(text: row['notes'] as String? ?? '');
    String? value;
    try {
      value = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr('یادداشت اتصال', 'Session note')),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: InputDecoration(
              helperText: tr('رمز عبور وارد نکنید', 'Do not enter passwords'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr('انصراف', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(tr('ذخیره', 'Save')),
            ),
          ],
        ),
      );
    } finally {
      // The dialog may still be animating out after its future completes.
      WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
    }
    if (!mounted || value == null) return;
    setState(() => _saving = true);
    try {
      final saved = await widget.store.updateNotes(row['id'] as String, value);
      if (!mounted) return;
      if (!saved) throw StateError('Session no longer exists');
      _reload(_offset);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('ذخیره یادداشت انجام نشد', 'Could not save note')),
      ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('تاریخچه اتصالات', 'Session history'),
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _filter,
              enabled: !_saving,
              decoration: InputDecoration(
                labelText: tr('شناسه داخلی دستگاه', 'Internal device ID'),
                suffixIcon: IconButton(
                  tooltip: tr('فیلتر', 'Filter'),
                  onPressed: _saving ? null : () {
                    final value = _filter.text.trim();
                    _deviceId = value.isEmpty ? null : value;
                    _reload(0);
                  },
                  icon: const Icon(Icons.search),
                ),
              ),
              onSubmitted: (value) {
                _deviceId = value.trim().isEmpty ? null : value.trim();
                _reload(0);
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Map<String, Object?>>>(
                future: _rows,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: TextButton(
                      onPressed: () => _reload(_offset),
                      child: Text(tr('خطا؛ تلاش مجدد', 'Load failed; retry')),
                    ));
                  }
                  final rows = snapshot.data ?? [];
                  final visible = rows.take(_pageSize).toList();
                  return Column(children: [
                    Expanded(
                      child: visible.isEmpty
                          ? Center(child: Text(tr('سابقه‌ای ثبت نشده است', 'No recorded sessions')))
                          : ListView.builder(
                              itemCount: visible.length,
                              itemBuilder: (context, index) {
                                final row = visible[index];
                                return Card(child: ListTile(
                                  title: Text('${row['device_name'] ?? row['remote_id']}'),
                                  subtitle: Text(
                                    '${row['remote_id']} | ${row['outcome']}\n'
                                    '${row['started_at']} — ${row['ended_at'] ?? '—'}\n'
                                    '${row['notes'] ?? ''}',
                                  ),
                                  isThreeLine: true,
                                  trailing: IconButton(
                                    tooltip: tr('ویرایش یادداشت', 'Edit note'),
                                    onPressed: _saving ? null : () => _edit(row),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                ));
                              },
                            ),
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      TextButton(
                        onPressed: _offset == 0 || _saving ? null : () => _reload(_offset - _pageSize),
                        child: Text(tr('قبلی', 'Previous')),
                      ),
                      Text('${_offset ~/ _pageSize + 1}'),
                      TextButton(
                        onPressed: rows.length <= _pageSize || _saving ? null : () => _reload(_offset + _pageSize),
                        child: Text(tr('بعدی', 'Next')),
                      ),
                    ]),
                  ]);
                },
              ),
            ),
          ],
        ),
      );
}
