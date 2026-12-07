// বন্ধু — নিজের ট্যাব (ওয়েব v2.6-এর Friend.tsx-এর পোর্ট):
// ওপরে অ্যানালিটিক্সের সারাংশ (বন্ধু যা দেখছে), নিচে চ্যাট।
// বন্ধু তোমার ডেটা (কাজ, নামাজ, আপলোড, ক্লায়েন্ট, আয়) দেখে উত্তর দেয় —
// কোনো মডেলের দাবি নেই, অ্যাপের ভেতরে কোনো ব্যাখ্যা নেই।
import 'package:flutter/material.dart';
import '../mentor.dart';
import '../store.dart';
import '../widgets/visual.dart';
import 'mentor_chat.dart';

const _barColors = [
  Color(0xFFE15708),
  Color(0xFF07522D),
  Color(0xFFD5B266),
  Color(0xFFF26A0B),
  Color(0xFF2B2118),
];

class FriendScreen extends StatefulWidget {
  const FriendScreen({super.key});
  @override
  State<FriendScreen> createState() => _FriendScreenState();
}

class _FriendScreenState extends State<FriendScreen> {
  MentorData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<MentorData> _load() async {
    final data = await loadMentorData();
    if (mounted) {
      setState(() {
        _data = data;
        _loading = false;
      });
    }
    return data;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _data == null) {
      return const Center(child: Text('…'));
    }
    final db = _data!;
    final today = todayStr();
    final g = mentorGuidance(db);
    final stats = computeStats(db);

    final todays = db.tasks.where((t) => t['date'] == today).toList();
    final done = todays.where((t) => t['done'] == true).length;
    final prayerDay = db.prayers.where((p) => p['date'] == today).toList();
    var prayersDone = 0;
    if (prayerDay.isNotEmpty) {
      prayersDone = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']
          .map((k) => prayerDay.first[k])
          .where((v) => v == 'ontime' || v == 'late')
          .length;
    }
    final uploadToday =
        db.uploadDays.where((u) => u['date'] == today).toList();
    final uploaded = uploadToday.isNotEmpty &&
        (uploadToday.first['personal'] == true ||
            uploadToday.first['zauqin'] == true);
    final overdue = db.leads
        .where((l) =>
            (l['followUp'] as String?) != null &&
            (l['followUp'] as String).isNotEmpty &&
            (l['followUp'] as String).compareTo(today) < 0 &&
            l['callStatus'] != 'confirmed' &&
            l['callStatus'] != 'dropped')
        .toList();
    final dueToday = db.leads
        .where((l) =>
            l['followUp'] == today &&
            l['callStatus'] != 'confirmed' &&
            l['callStatus'] != 'dropped')
        .toList();
    final monthIncome = db.income
        .where((e) => (e['month'] as String?) == today.substring(0, 7))
        .fold<int>(
            0, (a, e) => a + ((e['amount'] as num?)?.toInt() ?? 0));
    final sorted = [...g.parts]..sort((a, b) => a.score.compareTo(b.score));
    final weakest = sorted.first;

    return RefreshIndicator(
      onRefresh: () async {
        await _load();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('আমার বন্ধু',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _RingStat(
                      value: g.numberOneScore,
                      total: 100,
                      center: '${g.numberOneScore}',
                      label: 'স্কোর /১০০',
                      color: const Color(0xFFE15708),
                    ),
                    _RingStat(
                      value: done,
                      total: todays.length,
                      center: '$done/${todays.length}',
                      label: 'কাজ শেষ',
                      color: const Color(0xFF07522D),
                    ),
                    _RingStat(
                      value: prayersDone,
                      total: 5,
                      center: '$prayersDone/৫',
                      label: 'নামাজ',
                      color: const Color(0xFFD5B266),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < g.parts.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: BarRow(
                      label: g.parts[i].label,
                      done: g.parts[i].score,
                      total: 20,
                      color: _barColors[i % _barColors.length],
                    ),
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChipPill('ধারা ${stats.streak} দিন'),
                    ChipPill(uploaded ? 'আপলোড হয়েছে ✓' : 'আপলোড হয়নি'),
                    ChipPill(overdue.isNotEmpty
                        ? 'ফলো-আপ ${overdue.length}টা পেরিয়ে গেছে'
                        : dueToday.isNotEmpty
                            ? 'ফলো-আপ আজ ${dueToday.length}টা'
                            : 'ফলো-আপ কিছু বাকি নেই'),
                    ChipPill('এই মাসে আয় $monthIncome টাকা'),
                    ChipPill('সবচেয়ে দুর্বল: ${weakest.label}'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          MentorChat(data: db, reload: _load),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _RingStat extends StatelessWidget {
  final int value;
  final int total;
  final String center;
  final String label;
  final Color color;
  const _RingStat({
    required this.value,
    required this.total,
    required this.center,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProgressRing(
          value: value,
          total: total,
          size: 86,
          stroke: 9,
          color: color,
          center: Text(
            center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
