// ট্র্যাকিং — আসল স্ক্রিন টাইম + প্রতি-অ্যাপ সীমা।
import 'package:flutter/material.dart';
import '../tracking.dart';
import '../store.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});
  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  Map<String, int> _usage = {};
  Map<String, int> _limits = {};
  bool _usageAccess = false;
  bool _a11y = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final usage = await getTodayUsage();
    final limits = await limitsFromCloud();
    await syncLimitsToNative(limits);
    final ua = await hasUsageAccess();
    final a11y = await isAccessibilityEnabled();
    if (mounted) {
      setState(() {
        _usage = usage;
        _limits = limits;
        _usageAccess = ua;
        _a11y = a11y;
        _loading = false;
      });
    }
  }

  Future<void> _sync() async {
    for (final e in _usage.entries) {
      await logUsage(socialPackages[e.key] ?? e.key, e.value);
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('সিঙ্ক হয়েছে।')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('ট্র্যাকিং', style: TextStyle(fontSize: 24)),
        const SizedBox(height: 12),
        if (!_usageAccess)
          ElevatedButton(
            onPressed: openUsageAccessSettings,
            child: const Text('Usage Access দাও'),
          ),
        if (!_a11y)
          ElevatedButton(
            onPressed: openAccessibilitySettings,
            child: const Text('Accessibility চালু করো'),
          ),
        if (_usageAccess && _a11y)
          ElevatedButton(
            onPressed: () async {
              await startTracking();
              await _sync();
            },
            child: const Text('ট্র্যাকিং চালু + সিঙ্ক'),
          ),
        const SizedBox(height: 12),
        if (_loading)
          const Text('…')
        else if (_usage.isEmpty)
          const Text('আজ এখনো কিছু নেই।')
        else
          for (final e in _usage.entries)
            _UsageRow(
              name: socialPackages[e.key] ?? e.key,
              minutes: e.value,
              limit: _limits[socialPackages[e.key] ?? e.key],
              onLimit: (m) async {
                await setLimit(socialPackages[e.key] ?? e.key, m);
                await _load();
              },
            ),
      ],
    );
  }
}

class _UsageRow extends StatelessWidget {
  final String name;
  final int minutes;
  final int? limit;
  final ValueChanged<int> onLimit;
  const _UsageRow({
    required this.name,
    required this.minutes,
    required this.limit,
    required this.onLimit,
  });

  @override
  Widget build(BuildContext context) {
    final over = limit != null && minutes > limit!;
    return Card(
      child: ListTile(
        title: Text(name),
        subtitle: Text(
          limit == null ? '$minutes মিনিট' : '$minutes / $limit মিনিট',
          style: TextStyle(color: over ? Colors.red : null),
        ),
        trailing: PopupMenuButton<int>(
          icon: const Icon(Icons.more_horiz),
          onSelected: onLimit,
          itemBuilder: (_) => const [
            PopupMenuItem(value: 15, child: Text('সীমা: ১৫ মিনিট')),
            PopupMenuItem(value: 30, child: Text('সীমা: ৩০ মিনিট')),
            PopupMenuItem(value: 60, child: Text('সীমা: ৬০ মিনিট')),
            PopupMenuItem(value: 120, child: Text('সীমা: ২ ঘণ্টা')),
          ],
        ),
      ),
    );
  }
}
