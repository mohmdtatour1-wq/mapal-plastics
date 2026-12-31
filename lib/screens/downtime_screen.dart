import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DowntimeScreen extends StatefulWidget {
  const DowntimeScreen({super.key});
  @override
  State<DowntimeScreen> createState() => _DowntimeScreenState();
}

class _DowntimeScreenState extends State<DowntimeScreen> {
  final form = GlobalKey<FormState>();
  final machine = TextEditingController();
  final minutes = TextEditingController();
  final reason = TextEditingController();
  List<Map<String, dynamic>> records = [];
  bool ready = false;
  bool saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('mapal_downtime');
      final loaded = raw == null
          ? <Map<String, dynamic>>[]
          : (jsonDecode(raw) as List)
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
      if (!mounted) return;
      setState(() {
        records = loaded;
        ready = true;
        error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Could not load downtime records. Nothing was changed.';
      });
    }
  }

  Future<void> save() async {
    if (!ready || saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    final next = [
      ...records,
      {
        'machine': machine.text.trim(),
        'minutes': double.parse(minutes.text.trim()),
        'reason': reason.text.trim(),
        'recordedAt': DateTime.now().toIso8601String(),
      },
    ];
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString('mapal_downtime', jsonEncode(next))) {
        throw StateError('Save failed');
      }
      if (!mounted) return;
      setState(() => records = next);
      machine.clear();
      minutes.clear();
      reason.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save downtime. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    machine.dispose();
    minutes.dispose();
    reason.dispose();
    super.dispose();
  }

  String? requiredText(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;
  String? durationText(String? value) {
    final n = double.tryParse(value?.trim() ?? '');
    return n == null || !n.isFinite || n <= 0
        ? 'Enter a positive number of minutes'
        : null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Machine downtime')),
    body: !ready
        ? Center(
            child: error == null
                ? const CircularProgressIndicator()
                : Text(error!),
          )
        : Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: machine,
                  decoration: const InputDecoration(labelText: 'Machine'),
                  validator: requiredText,
                ),
                TextFormField(
                  controller: minutes,
                  decoration: const InputDecoration(
                    labelText: 'Duration (minutes)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: durationText,
                ),
                TextFormField(
                  controller: reason,
                  decoration: const InputDecoration(labelText: 'Reason'),
                  validator: requiredText,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: saving ? null : save,
                  child: const Text('Save downtime'),
                ),
                const SizedBox(height: 24),
                const Text('Downtime history'),
                if (records.isEmpty) const Text('No downtime recorded yet'),
                ...records.reversed.map(
                  (r) => Card(
                    child: ListTile(
                      title: Text('${r['machine']} - ${r['minutes']} min'),
                      subtitle: Text('${r['reason']}\n${r['recordedAt']}'),
                    ),
                  ),
                ),
              ],
            ),
          ),
  );
}
