// সপ্তাহের পরিকল্পনা (v2.4) — লক্ষ্য ভিউতে বসে। প্ল্যান ট্যাব নেই;
// পরিকল্পনা দোরেমনের সাথে কথায় হয়; এখানে শুধু দেখো (read-only)।
// অতিরিক্ত কাজ যোগ করার ফরম বাদ — আজ ট্যাবে কাজ যোগ করার ফরমই আছে।
import 'package:flutter/material.dart';
import '../store.dart';

class PlanSection extends StatefulWidget {
  const PlanSection({super.key});
  @override
  State<PlanSection> createState() => _PlanSectionState();
}

class _PlanSectionState extends State<PlanSection> {
  List<Map<String, dynamic>> _days = [];
  List<Map<String, dynamic>> _goals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final days = await planDaysFromCloud();
    final goals = await goalProgressFromCloud();
    if (mounted) {
      setState(() {
        _days = days;
        _goals = goals;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Text('…');
    final today = todayStr();
    final weekDates = [
      for (var i = 0; i < 7; i++) addDaysStr(today, i),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('এই সপ্তাহের পরিকল্পনা', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        // সপ্তাহের গ্রিড — কোন দিনে প্ল্যান আছে
        Row(
          children: [
            for (final d in weekDates)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _days.any((p) => p['date'] == d)
                        ? const Color(0xFFFDEEDE)
                        : null,
                    border: Border.all(color: const Color(0xFFEADFC6)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    d.substring(5),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_days.isEmpty)
          const Text('কোনো প্ল্যান নেই।')
        else
          for (final d in _days)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(d['date'] as String? ?? ''),
              subtitle: Text(d['note'] as String? ?? ''),
            ),
        const SizedBox(height: 12),
        // লক্ষ্য — শুধু দেখো (দোরেমন বসায়)
        const Text('লক্ষ্য', style: TextStyle(fontSize: 18)),
        if (_goals.isEmpty)
          const Text('কোনো লক্ষ্য নেই।')
        else
          for (final g in _goals)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(g['key'] as String? ?? ''),
              trailing: Text('${g['value']}'),
            ),
      ],
    );
  }
}
