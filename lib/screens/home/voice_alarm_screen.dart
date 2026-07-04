import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../core/constants/hive_keys.dart';
import '../../widgets/glass_card.dart';

class VoiceAlarmScreen extends StatefulWidget {
  const VoiceAlarmScreen({super.key, this.initialCommand});

  final String? initialCommand;

  @override
  State<VoiceAlarmScreen> createState() => _VoiceAlarmScreenState();
}

class _VoiceAlarmScreenState extends State<VoiceAlarmScreen> {
  static const String _alarmsKey = 'voice_alarms';

  final List<Map<String, dynamic>> _alarms = [];
  Timer? _ticker;
  bool _initialCommandHandled = false;

  @override
  void initState() {
    super.initState();
    _loadAlarms();
    _ticker = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkDueAlarms(),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadAlarms() async {
    final box = Hive.box(HiveKeys.settingsBox);
    final raw = box.get(_alarmsKey);

    _alarms
      ..clear()
      ..addAll(_normalizeAlarms(raw));
    _sortAlarms();

    if (mounted) {
      setState(() {});
    }

    if (!_initialCommandHandled) {
      _initialCommandHandled = true;
      await _handleInitialVoiceCommand();
    }
  }

  List<Map<String, dynamic>> _normalizeAlarms(dynamic raw) {
    if (raw is! List) return const [];

    return raw
        .whereType<Map>()
        .map(
          (item) => <String, dynamic>{
            'id': (item['id'] ?? '').toString(),
            'hour': (item['hour'] as num?)?.toInt() ?? 7,
            'minute': (item['minute'] as num?)?.toInt() ?? 0,
            'label': (item['label'] ?? 'Alarm').toString(),
            'enabled': (item['enabled'] as bool?) ?? true,
            'lastTriggeredDate': (item['lastTriggeredDate'] ?? '').toString(),
          },
        )
        .toList();
  }

  void _sortAlarms() {
    _alarms.sort((a, b) {
      final ah = (a['hour'] as int?) ?? 0;
      final am = (a['minute'] as int?) ?? 0;
      final bh = (b['hour'] as int?) ?? 0;
      final bm = (b['minute'] as int?) ?? 0;
      final left = (ah * 60) + am;
      final right = (bh * 60) + bm;
      return left.compareTo(right);
    });
  }

  Future<void> _saveAlarms() async {
    final box = Hive.box(HiveKeys.settingsBox);
    await box.put(_alarmsKey, _alarms);
  }

  Future<void> _handleInitialVoiceCommand() async {
    final command = widget.initialCommand?.trim() ?? '';
    if (command.isEmpty) return;

    final time = _extractTime(command);
    if (time == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not read time. Try: set alarm 6:30 am')),
      );
      return;
    }

    await _addAlarm(time: time, label: 'Voice Alarm');
    if (!mounted) return;

    final formatted = MaterialLocalizations.of(context).formatTimeOfDay(time);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Alarm created for $formatted')),
    );
  }

  Future<void> _pickAndAddAlarm() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;

    await _addAlarm(time: picked);
  }

  Future<void> _addAlarm({
    required TimeOfDay time,
    String label = 'Alarm',
  }) async {
    final alarm = <String, dynamic>{
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'hour': time.hour,
      'minute': time.minute,
      'label': label,
      'enabled': true,
      'lastTriggeredDate': '',
    };

    _alarms.add(alarm);
    _sortAlarms();
    await _saveAlarms();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _checkDueAlarms() async {
    if (!mounted || _alarms.isEmpty) return;

    final now = DateTime.now();
    final todayKey = _dateKey(now);
    var changed = false;

    for (final alarm in _alarms) {
      final enabled = (alarm['enabled'] as bool?) ?? false;
      final hour = (alarm['hour'] as int?) ?? -1;
      final minute = (alarm['minute'] as int?) ?? -1;

      if (!enabled) continue;
      if (hour != now.hour || minute != now.minute) continue;

      final last = (alarm['lastTriggeredDate'] ?? '').toString();
      if (last == todayKey) continue;

      alarm['lastTriggeredDate'] = todayKey;
      changed = true;

      final time = TimeOfDay(hour: hour, minute: minute);
      final formatted = MaterialLocalizations.of(context).formatTimeOfDay(time);
      final label = (alarm['label'] ?? 'Alarm').toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label - $formatted')),
      );
    }

    if (changed) {
      await _saveAlarms();
      if (mounted) {
        setState(() {});
      }
    }
  }

  TimeOfDay? _extractTime(String command) {
    final lower = command.toLowerCase();
    final match = RegExp(r'(\d{1,2})(?::(\d{2}))?\s*(am|pm)?').firstMatch(lower);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
    final meridiem = match.group(3);

    if (hour == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return null;
    }

    if (meridiem != null) {
      if (hour == 12) {
        hour = meridiem == 'am' ? 0 : 12;
      } else if (meridiem == 'pm') {
        hour += 12;
      }
    }

    if (hour < 0 || hour > 23) return null;

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Alarm')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickAndAddAlarm,
        icon: const Icon(Icons.alarm_add),
        label: const Text('Add Alarm'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Voice command examples', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 8),
                  Text('- set alarm 6 am'),
                  Text('- set alarm 6:30 am'),
                  Text('- set alarm 18:15'),
                  Text('- open alarm page'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_alarms.isEmpty)
              const GlassCard(
                child: Text('No alarms yet. Use the mic command or tap Add Alarm.'),
              )
            else
              ..._alarms.map((alarm) {
                final time = TimeOfDay(
                  hour: (alarm['hour'] as int?) ?? 0,
                  minute: (alarm['minute'] as int?) ?? 0,
                );
                final formatted = MaterialLocalizations.of(context).formatTimeOfDay(time);
                final enabled = (alarm['enabled'] as bool?) ?? true;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: Row(
                      children: [
                        const Icon(Icons.alarm_outlined),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatted, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text((alarm['label'] ?? 'Alarm').toString()),
                            ],
                          ),
                        ),
                        Switch(
                          value: enabled,
                          onChanged: (value) async {
                            alarm['enabled'] = value;
                            await _saveAlarms();
                            if (!mounted) return;
                            setState(() {});
                          },
                        ),
                        IconButton(
                          onPressed: () async {
                            _alarms.removeWhere((a) => a['id'] == alarm['id']);
                            await _saveAlarms();
                            if (!mounted) return;
                            setState(() {});
                          },
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
