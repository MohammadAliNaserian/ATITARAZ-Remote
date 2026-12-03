import 'package:flutter/material.dart';
import 'company_store.dart';

/// Local company management; does not initiate remote sessions.
class ProfessionalCompanyManagementPage extends StatefulWidget {
  const ProfessionalCompanyManagementPage({
    super.key,
    required this.store,
    required this.newId,
  });

  final ProfessionalCompanyStore store;
  final String Function() newId;

  @override
  State<ProfessionalCompanyManagementPage> createState() =>
      _ProfessionalCompanyManagementPageState();
}

class _ProfessionalCompanyManagementPageState
    extends State<ProfessionalCompanyManagementPage> {
  String _search = '';
  bool _busy = false;
  late Future<List<Map<String, Object?>>> _rows;

  @override
  void initState() {
    super.initState();
    _rows = widget.store.list();
  }

  void _refresh() {
    final rows = widget.store.list(search: _search);
    setState(() {
      _rows = rows;
    });
  }

  Future<void> _edit([Map<String, Object?>? row]) async {
    if (_busy) return;
    var name = row?['name'] as String? ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(row == null ? 'Add company' : 'Rename company'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          onChanged: (value) => name = value,
          decoration: const InputDecoration(labelText: 'Company name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, name.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (!mounted || result == null) return;
    await _mutate(() async {
      if (row == null) {
        await widget.store.add(widget.newId(), result);
      } else {
        if (!await widget.store.rename(row['id'] as String, result)) {
          throw StateError('Company no longer exists');
        }
      }
    });
  }

  Future<void> _remove(Map<String, Object?> row) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete company?'),
        content: Text(row['name'] as String),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _mutate(() async {
      if (!await widget.store.remove(row['id'] as String)) {
        throw StateError('Company no longer exists');
      }
    });
  }

  Future<void> _mutate(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not save changes. Check the name or linked devices.'),
        ));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _refresh();
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Companies')),
    floatingActionButton: FloatingActionButton(
      onPressed: _busy ? null : () => _edit(),
      tooltip: 'Add company',
      child: const Icon(Icons.add),
    ),
    body: Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          decoration: const InputDecoration(
            labelText: 'Search companies', prefixIcon: Icon(Icons.search)),
          onChanged: (value) {
            _search = value;
            _refresh();
          },
        ),
      ),
      if (_busy) const LinearProgressIndicator(),
      Expanded(child: FutureBuilder<List<Map<String, Object?>>>(
        future: _rows,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: TextButton(
              onPressed: _refresh, child: const Text('Load failed. Retry')));
          }
          final rows = snapshot.data ?? [];
          if (rows.isEmpty) return const Center(child: Text('No companies'));
          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              return ListTile(
                title: Text(row['name'] as String),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(tooltip: 'Rename', icon: const Icon(Icons.edit),
                    onPressed: _busy ? null : () => _edit(row)),
                  IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline),
                    onPressed: _busy ? null : () => _remove(row)),
                ]),
              );
            },
          );
        },
      )),
    ]),
  );
}
