// রিপোর্ট ট্যাব — ভিজ্যুয়াল সারাংশ (ওয়েব v2.6-এর Report.tsx +
// ReportSection.tsx-এর পোর্ট): বড় রিং + ক্ষেত্রের বার + ৭ দিনের গ্রাফ +
// সাপ্তাহিক পর্যালোচনা + আপলোড ধারাবাহিকতা + ডিসট্রাকশনের খরচ।
import 'package:flutter/material.dart';
import '../mentor.dart';
import '../store.dart';
import '../widgets/visual.dart';

const _partColors = {
  'upload': Color(0xFFE15708),
  'task': Color(0xFF07522D),
  'prayer': Color(0xFFD5B266),
  'learn': Color(0xFFB64605),
  'discipline': Color(0xFF6B5D4F),
};

const _dayNames = ['সোম', 'মঙ্গল', 'বুধ', 'বৃহ', 'শুক্র', 'শনি', 'রবি'];

const _distractionFix = {
  'রিলস': 'রাত ৯টায় ফোন অন্য ঘরে চার্জে দাও।',
  'ফেসবুক': 'অ্যাপটা হোম স্ক্রিন থেকে সরাও, শুধু কাজের সময় ব্রাউজারে খুলো।',
  'ইউটিউব': 'দেখার আগে একটা কাজ শেষ করো — তারপর ২০ মিনিটের সীমা।',
  'ক্লান্তি': 'ঘুমটা ঠিক করো, রাত ১১টার মধ্যে ঘুমোতে যাও।',
  'বন্ধু': 'কাজের সময় ফোন সাইলেন্ট রাখো।',
  'মন খারাপ': 'বদলে ৫ মিনিট হাঁটো বা নামাজ পড়ো।',
  'ঘুম': 'ঘুমের সময়টা ঠিক রাখো।',
  'অন্যান্য': 'যা distract করছে, সেটা কাজের সময় থেকে সরিয়ে রাখো।',
};

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  MentorData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await loadMentorData();
    if (mounted) {
      setState(() {
        _data = data;
        _loading = false;
      });
    }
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
    final review = weeklyReview(db);
    final streak = uploadStreak(db);

    // গত ৭ দিন — কাজ ও নামাজ
    final last7 = List.generate(7, (i) => addDaysStr(today, -(6 - i)));
    final weekTasks = last7.map((d) {
      final ts = db.tasks.where((t) => t['date'] == d).toList();
      return {
        'date': d,
        'done': ts.where((t) => t['done'] == true).length,
        'total': ts.length,
      };
    }).toList();
    final weekPrayers = last7.map((d) {
      final p = db.prayers.where((x) => x['date'] == d).toList();
      var ontime = 0;
      if (p.isNotEmpty) {
        ontime = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']
            .map((k) => p.first[k])
            .where((v) => v == 'ontime')
            .length;
      }
      return {'date': d, 'ontime': ontime};
    }).toList();

    // এই সপ্তাহ (সোম–রবি) — আপলোড
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final weekDays = List.generate(
      7,
      (i) => dateStr(monday.add(Duration(days: i))),
    );
    final weekDone = weekDays.where((d) {
      final u = db.uploadDays.where((x) => x['date'] == d).toList();
      return u.isNotEmpty &&
          (u.first['personal'] == true || u.first['zauqin'] == true);
    }).length;
    final monthDone = db.uploadDays
        .where((u) =>
            (u['date'] as String? ?? '').startsWith(today.substring(0, 7)) &&
            (u['personal'] == true || u['zauqin'] == true))
        .length;

    // ডিসট্রাকশনের খরচ — গত ৭ দিন
    var costMinutes = 0;
    var costTasks = 0;
    for (var i = 0; i < 7; i++) {
      final d = addDaysStr(today, -i);
      costMinutes += db.appUsage
          .where((u) => u['date'] == d)
          .fold<int>(0, (a, u) => a + ((u['minutes'] as num?)?.toInt() ?? 0));
      costTasks +=
          db.tasks.where((t) => t['date'] == d && t['done'] == true).length;
    }
    final insight = _distractionInsight(db);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('রিপোর্ট',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          // হিরো — বড় রিং + শিরোনাম + ধারা
          GlassCard(
            child: Row(
              children: [
                ProgressRing(
                  value: g.numberOneScore,
                  total: 100,
                  size: 110,
                  stroke: 11,
                  color: const Color(0xFFE15708),
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${g.numberOneScore}',
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                      const Text('/১০০',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.headline,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(g.encouragement,
                          style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text('${stats.streak}',
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE15708))),
                    const Text('দিনের ধারা',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (g.celebrate)
            GlassCard(
              child: Text(g.celebrateText,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          if (g.celebrate) const SizedBox(height: 12),
          // চার ক্ষেত্র — ভিজ্যুয়াল বার
          GlassCard(
            child: Column(
              children: [
                for (var i = 0; i < g.parts.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                        bottom: i == g.parts.length - 1 ? 0 : 8),
                    child: BarRow(
                      label: g.parts[i].label,
                      done: g.parts[i].score,
                      total: 20,
                      color: _partColors[g.parts[i].key] ??
                          const Color(0xFFE15708),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // কাজ — গত ৭ দিন
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('কাজ — গত ৭ দিন',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final d in weekTasks)
                  _ChartRow(
                    label: d['date'] == today ? 'আজ' : (d['date'] as String).substring(5),
                    frac: (d['total'] as int) == 0
                        ? 0
                        : (d['done'] as int) / (d['total'] as int),
                    value: '${d['done']}/${d['total']}',
                    color: const Color(0xFF07522D),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // নামাজ — গত ৭ দিন
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('নামাজ — গত ৭ দিন',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final d in weekPrayers)
                  _ChartRow(
                    label: d['date'] == today ? 'আজ' : (d['date'] as String).substring(5),
                    frac: (d['ontime'] as int) / 5,
                    value: '${d['ontime']}/৫',
                    color: const Color(0xFFD5B266),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // সাপ্তাহিক পর্যালোচনা
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('সাপ্তাহিক পর্যালোচনা',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    ChipPill('স্কোর ${review.score}/১০০'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(review.summary, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 8),
                const Text('এই সপ্তাহে যা ভালো হয়েছে',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                for (final w in review.wins)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('✓ $w', style: const TextStyle(fontSize: 13)),
                  ),
                const SizedBox(height: 8),
                const Text('আগামী সপ্তাহে যা বদলাতে হবে',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                for (final m in review.mustChange)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('• ${m.area}: ${m.action}',
                        style: const TextStyle(fontSize: 13)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // আপলোড ধারাবাহিকতা
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('প্রতিদিন আপলোড',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    ChipPill(
                        'স্ট্রিক ${streak.streak} দিন · সেরা ${streak.best}'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                    'এই সপ্তাহে $weekDone/${db.weeklyTarget} দিন · এই মাসে $monthDone দিন',
                    style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 8),
                for (var i = 0; i < weekDays.length; i++)
                  Builder(
                    builder: (_) {
                      final date = weekDays[i];
                      final u = db.uploadDays
                          .where((x) => x['date'] == date)
                          .toList();
                      final personal =
                          u.isNotEmpty && u.first['personal'] == true;
                      final zauqin =
                          u.isNotEmpty && u.first['zauqin'] == true;
                      final onTime = u.isEmpty
                          ? null
                          : u.first['onTime'] as bool?;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 92,
                              child: Text(
                                '${_dayNames[i]} · ${date == today ? 'আজ' : date.substring(5)}',
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                            ChipPill('পার্সোনাল ${personal ? '✓' : '–'}',
                                background: personal
                                    ? const Color(0xFFDDF3D5)
                                    : null),
                            const SizedBox(width: 6),
                            ChipPill('ZAUQIN ${zauqin ? '✓' : '–'}',
                                background: zauqin
                                    ? const Color(0xFFDDF3D5)
                                    : null),
                            const SizedBox(width: 6),
                            ChipPill(
                              onTime == true
                                  ? 'সময়মতো ✓'
                                  : onTime == false
                                      ? 'দেরি'
                                      : 'সময়?',
                              background: onTime == true
                                  ? const Color(0xFF07522D)
                                  : onTime == false
                                      ? const Color(0xFFD5B266)
                                      : null,
                              foreground:
                                  onTime == true ? Colors.white : null,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ডিসট্রাকশনের খরচ
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ডিসট্রাকশনের খরচ — এই সপ্তাহে',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    'স্ক্রিনে গেছে $costMinutes মিনিট · কাজ শেষ হয়েছে $costTasksটা',
                    style: const TextStyle(fontSize: 13)),
                if (insight != null) ...[
                  const SizedBox(height: 6),
                  Text('• সবচেয়ে বেশি: ${insight['top']} (${insight['topDays']} দিন) · মন: ${insight['topMood']}',
                      style: const TextStyle(fontSize: 13)),
                  Text('• গড় স্ক্রিন: ${insight['avg']} মিনিট',
                      style: const TextStyle(fontSize: 13)),
                  Text('• ${insight['fix']}',
                      style: const TextStyle(fontSize: 13)),
                ] else
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                        '${db.distractionLogs.length} দিনের নোট আছে।',
                        style: const TextStyle(fontSize: 13)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

Map<String, Object>? _distractionInsight(MentorData db) {
  final logs = db.distractionLogs;
  if (logs.length < 3) return null;
  final freq = <String, int>{};
  final moodFreq = <String, int>{};
  var screenTotal = 0;
  for (final l in logs) {
    final ds = (l['distractions'] as List?) ?? [];
    for (final d in ds) {
      final k = d.toString();
      freq[k] = (freq[k] ?? 0) + 1;
    }
    final mood = (l['mood'] as String?) ?? '';
    moodFreq[mood] = (moodFreq[mood] ?? 0) + 1;
    screenTotal += (l['screenMinutes'] as num?)?.toInt() ?? 0;
  }
  final top = freq.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final topMood = moodFreq.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  if (top.isEmpty || topMood.isEmpty) return null;
  return {
    'top': top.first.key,
    'topDays': top.first.value,
    'topMood': topMood.first.key,
    'avg': screenTotal ~/ logs.length,
    'fix': _distractionFix[top.first.key] ?? _distractionFix['অন্যান্য']!,
  };
}

class _ChartRow extends StatelessWidget {
  final String label;
  final double frac;
  final String value;
  final Color color;
  const _ChartRow({
    required this.label,
    required this.frac,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(label,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: frac.clamp(0.0, 1.0),
                minHeight: 12,
                backgroundColor: const Color(0xFFEADFC6),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            child: Text(value,
                textAlign: TextAlign.right,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
