// প্রোফাইল প্যানেলের সেকশনগুলো (v2.4) — রিপোর্ট গ্রাফ এখানে;
// আয়/স্কিল/স্ক্রিন-টাইম অগ্রগতি (শুধু দেখো) লক্ষ্য ভিউতে (আর কোথাও নয়);
// চরিত্র বাছাই (পাবলিক বিল্ডে)। রিওয়ার্ড সিস্টেম পুরোপুরি বাদ।
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../store.dart';

const _incomeTarget = 100000; // ৳১,০০,০০০/মাস (ওয়েবের INCOME_TARGET)

/// ছোট বার (গ্রাফের বদলে — কোনো চার্ট প্যাকেজ নেই)।
class _Bar extends StatelessWidget {
  final double value; // 0..1
  const _Bar(this.value);
  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: value.clamp(0.0, 1.0).toDouble(),
      backgroundColor: const Color(0xFFEADFC6),
      color: const Color(0xFFE15708),
    );
  }
}

// --- রিপোর্ট গ্রাফ: গত ৭ দিন (কাজ, নামাজ, আপলোড) + দিনের স্কোর সারি ---
class ProfileReportSection extends StatefulWidget {
  const ProfileReportSection({super.key});
  @override
  State<ProfileReportSection> createState() => _ProfileReportSectionState();
}

class _ProfileReportSectionState extends State<ProfileReportSection> {
  List<Map<String, dynamic>> _tasks = [];
  List<Map<String, dynamic>> _prayers = [];
  List<Map<String, dynamic>> _uploads = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await tasksLastDays(7);
    final prayers = await prayersLastDays(7);
    final uploads = await uploadDaysFromCloud();
    if (mounted) {
      setState(() {
        _tasks = tasks;
        _prayers = prayers;
        _uploads = uploads;
        _loading = false;
      });
    }
  }

  String _shortDate(String date) => date.substring(5); // MM-DD

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Text('…');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('কাজ — গত ৭ দিন', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final t in _tasks)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                SizedBox(width: 52, child: Text(_shortDate(t['date'] as String))),
                Expanded(
                  child: _Bar((t['total'] as int) == 0
                      ? 0
                      : (t['done'] as int) / (t['total'] as int)),
                ),
                const SizedBox(width: 8),
                Text('${t['done']}/${t['total']}'),
              ],
            ),
          ),
        const SizedBox(height: 8),
        const Text('নামাজ — গত ৭ দিন (সময়মতো, ৫-এর মধ্যে)',
            style: TextStyle(fontWeight: FontWeight.bold)),
        for (final p in _prayers)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                SizedBox(width: 52, child: Text(_shortDate(p['date'] as String))),
                Expanded(
                  child: _Bar((p['total'] as int) == 0
                      ? 0
                      : (p['onTime'] as int) / 5),
                ),
                const SizedBox(width: 8),
                Text('${p['onTime']}/5'),
              ],
            ),
          ),
        const SizedBox(height: 8),
        const Text('আপলোড — গত ৭ দিন', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final t in _tasks)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                SizedBox(width: 52, child: Text(_shortDate(t['date'] as String))),
                Builder(
                  builder: (_) {
                    final hit = _uploads
                        .where((u) => u['date'] == t['date'])
                        .toList();
                    final personal =
                        hit.isNotEmpty && hit.first['personal'] == true;
                    final zauqin =
                        hit.isNotEmpty && hit.first['zauqin'] == true;
                    return Text(
                      'পার্সোনাল ${personal ? '✓' : '–'} · ZAUQIN ${zauqin ? '✓' : '–'}',
                    );
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// --- আয়/স্কিল/স্ক্রিন-টাইম অগ্রগতি (শুধু দেখো) ---
class ProfileProgressSection extends StatefulWidget {
  const ProfileProgressSection({super.key});
  @override
  State<ProfileProgressSection> createState() => _ProfileProgressSectionState();
}

class _ProfileProgressSectionState extends State<ProfileProgressSection> {
  int _monthIncome = 0;
  List<Map<String, dynamic>> _skills = [];
  List<Map<String, dynamic>> _practice = [];
  Map<String, int> _usage = {};
  Map<String, int> _limits = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final income = await incomeFromCloud();
    final skills = await skillsFromCloud();
    final practice = await skillPracticeFromCloud();
    final usage = await todayUsageFromCloud();
    final limits = await limitsFromCloud();
    final now = DateTime.now();
    final month =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';
    var total = 0;
    for (final e in income) {
      if (e['month'] == month) total += (e['amount'] as int? ?? 0);
    }
    if (mounted) {
      setState(() {
        _monthIncome = total;
        _skills = skills;
        _practice = practice;
        _usage = usage;
        _limits = limits;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Text('…');
    final screenTotal = _usage.values.fold<int>(0, (a, b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('এজেন্সির আয় — ৳১,০০,০০০/মাসের দিকে',
            style: TextStyle(fontWeight: FontWeight.bold)),
        Text('এই মাসে: ৳$_monthIncome'),
        _Bar(_monthIncome / _incomeTarget),
        const SizedBox(height: 8),
        const Text('স্কিল', style: TextStyle(fontWeight: FontWeight.bold)),
        if (_skills.isEmpty)
          const Text('এখনো কোনো স্কিল যোগ করা হয়নি।')
        else
          for (final s in _skills)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s['name'] as String? ?? ''),
                  _Bar(((s['level'] as int? ?? 0)) / 100),
                  Text(
                    'অনুশীলন: ${_practice.where((p) => p['skillId'] == s['id']).fold<int>(0, (a, p) => a + ((p['minutes'] as int?) ?? 0))} মিনিট',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 8),
        const Text('স্ক্রিন টাইম — আজ', style: TextStyle(fontWeight: FontWeight.bold)),
        Text('মোট: $screenTotal মিনিট'),
        for (final e in _usage.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                SizedBox(width: 110, child: Text(e.key)),
                Expanded(
                  child: _Bar(_limits[e.key] == null
                      ? 0
                      : e.value / _limits[e.key]!),
                ),
                const SizedBox(width: 8),
                Text(
                  _limits[e.key] == null
                      ? '${e.value} মিনিট'
                      : '${e.value}/${_limits[e.key]} মিনিট',
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// --- চরিত্র বাছাই — পাবলিক বিল্ডে শুধু (প্রাইভেটে শুধু রুশদ) ---
// বাছাই এই ডিভাইসে থাকে (SharedPreferences) — Supabase-এ যায় না।
const _characters = [
  {'id': 'rushd', 'name': 'রুশদ'},
  {'id': 'noor', 'name': 'নূর'},
  {'id': 'tara', 'name': 'তারা'},
  {'id': 'alo', 'name': 'আলো'},
];

class CharacterPickerSection extends StatefulWidget {
  const CharacterPickerSection({super.key});
  @override
  State<CharacterPickerSection> createState() => _CharacterPickerSectionState();
}

class _CharacterPickerSectionState extends State<CharacterPickerSection> {
  String _picked = 'rushd';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _picked = p.getString('rushd_character_id') ?? 'rushd');
    }
  }

  Future<void> _pick(String id) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('rushd_character_id', id);
    setState(() => _picked = id);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('চরিত্র বাছো', style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8,
          children: [
            for (final c in _characters)
              ChoiceChip(
                label: Text(c['name']!),
                selected: _picked == c['id'],
                selectedColor: const Color(0xFFFDEEDE),
                onSelected: (_) => _pick(c['id']!),
              ),
          ],
        ),
      ],
    );
  }
}
