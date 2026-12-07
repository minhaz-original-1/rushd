// আজ ট্যাবের সেকশনগুলো (v2.4) — শেখা (আমল) এখানে ছোট সেকশন হিসেবে
// থাকে; অ্যালার্মের কোনো UI নেই (অটো অ্যালার্ম অদৃশ্য)। সঙ্গে কাউন্টডাউন,
// ডিসট্রাকশন চেক-ইন, ফোকাস টুল, প্রতিফলন ও আগামীকালের প্রস্তুতি।
import 'dart:async';
import 'package:flutter/material.dart';
import '../store.dart';

/// সেকশন শিরোনাম (সব সেকশনে একই)।
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(text, style: const TextStyle(fontSize: 18)),
    );
  }
}

// --- আজকের চিহ্ন (+/✕ ভিডিও-আপলোড মার্ক) — পুরনো লক্ষ্য ট্যাব থেকে ---
class UploadMarksSection extends StatefulWidget {
  const UploadMarksSection({super.key});
  @override
  State<UploadMarksSection> createState() => _UploadMarksSectionState();
}

class _UploadMarksSectionState extends State<UploadMarksSection> {
  Map<String, dynamic>? _uploadToday;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uploads = await uploadDaysFromCloud();
    final today = todayStr();
    final up = uploads.where((u) => u['date'] == today).toList();
    if (mounted) {
      setState(() {
        _uploadToday = up.isEmpty ? null : up.first;
        _loading = false;
      });
    }
  }

  Widget _markRow(String field, String label) {
    final done = _uploadToday?[field] as bool? ?? false;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _markButton('+', done, () async {
            if (!done) {
              await toggleUploadDay(field);
              await _load();
            }
          }),
          const SizedBox(width: 4),
          _markButton('✕', !done, () async {
            if (done) {
              await toggleUploadDay(field);
              await _load();
            }
          }),
        ],
      ),
    );
  }

  Widget _markButton(String icon, bool active, Future<void> Function() onTap) {
    return SizedBox(
      width: 32,
      height: 32,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          backgroundColor: active ? const Color(0xFFFDEEDE) : null,
        ),
        onPressed: onTap,
        child: Text(icon, style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Text('…');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _markRow('personal', 'পার্সোনাল ভিডিও'),
        _markRow('zauqin', 'ZAUQIN ভিডিও'),
      ],
    );
  }
}

// --- শেখা (আমল) — পুরনো আমল ট্যাব থেকে ---
// নামাজের চিহ্ন শুধু আজ-এর ওপরে; এখানে শুধু প্রতিদিন শেখা।
class LearningSection extends StatefulWidget {
  const LearningSection({super.key});
  @override
  State<LearningSection> createState() => _LearningSectionState();
}

class _LearningSectionState extends State<LearningSection> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await learningDaysFromCloud();
    if (mounted) setState(() {_items = items; _loading = false;});
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Text('…');
    if (_items.isEmpty) return const Text('এখনো কিছু শেখা জমা হয়নি।');
    return Column(
      children: [
        for (final l in _items.take(14))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l['topic'] as String? ?? ''),
            subtitle: Text(
              '${l['date'] as String? ?? ''} · ${(l['kind'] as String? ?? '') == 'islamic' ? 'ইসলামিক' : 'স্কিল'} · ${l['minutes'] ?? 0} মিনিট',
            ),
          ),
      ],
    );
  }
}

// --- মাসের কাউন্টডাউন (শুধু হিসাব, কোনো সার্ভার ডেটা নয়) ---
// "এই মাসে আর কয়দিন বাকি" + পুরো বছরের সংক্ষিপ্ত সারাংশ।
class CountdownSection extends StatefulWidget {
  const CountdownSection({super.key});
  @override
  State<CountdownSection> createState() => _CountdownSectionState();
}

class _CountdownSectionState extends State<CountdownSection> {
  bool _showYear = false;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final left = daysInMonth - now.day;
    const months = [
      'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _showYear = !_showYear),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${months[now.month - 1]} ${now.year} — এই মাসে আর'),
              Text(
                '$left দিন বাকি',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: daysInMonth,
                itemBuilder: (_, i) {
                  final d = i + 1;
                  final isToday = d == now.day;
                  final isPast = d < now.day;
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isToday
                          ? const Color(0xFFE15708)
                          : isPast
                              ? const Color(0xFFFDEEDE)
                              : null,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFEADFC6)),
                    ),
                    child: Text(
                      '$d',
                      style: TextStyle(
                        color: isToday ? Colors.white : null,
                        fontWeight: isToday ? FontWeight.bold : null,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        if (_showYear) ...[
          const SizedBox(height: 8),
          for (var m = 0; m < 12; m++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(months[m])),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: m < now.month - 1
                          ? 1
                          : m == now.month - 1
                              ? (now.day - 1) / daysInMonth
                              : 0,
                      backgroundColor: const Color(0xFFEADFC6),
                      color: const Color(0xFFE15708),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

// --- ডিসট্রাকশন চেক-ইন (লেখা: logDistraction; পড়া: distraction_logs) ---
class DistractionSection extends StatefulWidget {
  const DistractionSection({super.key});
  @override
  State<DistractionSection> createState() => _DistractionSectionState();
}

const _distractionOptions = ['রিলস', 'ইউটিউব', 'ফেসবুক', 'গেম', 'আড্ডা', 'অন্য'];
const _moodOptions = ['ভালো', 'ঠিকঠাক', 'খারাপ'];

class _DistractionSectionState extends State<DistractionSection> {
  final _picked = <String>{};
  String _mood = 'ঠিকঠাক';
  int _todayCount = 0;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _loadCount();
  }

  Future<void> _loadCount() async {
    final logs = await distractionLogsFromCloud();
    final today = todayStr();
    if (mounted) {
      setState(() => _todayCount = logs.where((l) => l['date'] == today).length);
    }
  }

  Future<void> _save() async {
    if (_picked.isEmpty) return;
    await logDistraction(
      distractions: _picked.toList(),
      trigger: '',
      mood: _mood,
      screenMinutes: 0,
    );
    setState(() {
      _saved = true;
      _picked.clear();
    });
    await _loadCount();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('আজ চেক-ইন: $_todayCount বার'),
        const SizedBox(height: 8),
        const Text('কী টানছিল?'),
        Wrap(
          spacing: 8,
          children: [
            for (final d in _distractionOptions)
              ChoiceChip(
                label: Text(d),
                selected: _picked.contains(d),
                selectedColor: const Color(0xFFFDEEDE),
                onSelected: (on) => setState(() {
                  if (on) {
                    _picked.add(d);
                  } else {
                    _picked.remove(d);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Text('মন কেমন?'),
        Wrap(
          spacing: 8,
          children: [
            for (final m in _moodOptions)
              ChoiceChip(
                label: Text(m),
                selected: _mood == m,
                selectedColor: const Color(0xFFFDEEDE),
                onSelected: (_) => setState(() => _mood = m),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _save,
          child: Text(_saved ? 'জমা হয়েছে ✓' : 'চেক-ইন জমা করো'),
        ),
      ],
    );
  }
}

// --- ফোকাস টুল: টাইমার + ভয়েস রিকল + ব্রেন ট্রেনিং (সব লোকাল;
// রিকলের স্কোর শুধু recall_attempts-এ জমা হয়) ---
class FocusToolsSection extends StatefulWidget {
  const FocusToolsSection({super.key});
  @override
  State<FocusToolsSection> createState() => _FocusToolsSectionState();
}

const _recallWords = ['নদী', 'পাহাড়', 'বই', 'আলো', 'সকাল'];

class _FocusToolsSectionState extends State<FocusToolsSection> {
  // ফোকাস টাইমার (২৫ মিনিট, লোকাল)
  static const _focusTotal = 25 * 60;
  int _focusLeft = _focusTotal;
  Timer? _timer;
  bool _running = false;

  // ভয়েস রিকল
  bool _wordsVisible = false;
  double _recallScore = 50;
  int _recallBest = 0;
  bool _recallSaved = false;

  // ব্রেন ট্রেনিং (সংখ্যা মনে রাখো, লোকাল)
  String _brainNumber = '';
  bool _brainVisible = false;
  final _brainInput = TextEditingController();
  String? _brainResult;

  @override
  void initState() {
    super.initState();
    _loadRecallBest();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _brainInput.dispose();
    super.dispose();
  }

  Future<void> _loadRecallBest() async {
    final attempts = await recallAttemptsFromCloud();
    var best = 0;
    for (final a in attempts) {
      final s = a['score'] as int? ?? 0;
      if (s > best) best = s;
    }
    if (mounted) setState(() => _recallBest = best);
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_focusLeft <= 0) {
          _timer?.cancel();
          setState(() {
            _running = false;
            _focusLeft = _focusTotal;
          });
        } else {
          setState(() => _focusLeft--);
        }
      });
      setState(() => _running = true);
    }
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _newBrainNumber() {
    final n = DateTime.now().microsecondsSinceEpoch % 9000 + 1000;
    setState(() {
      _brainNumber = '$n';
      _brainVisible = true;
      _brainResult = null;
      _brainInput.clear();
    });
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _brainVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ফোকাস টাইমার
        const Text('ফোকাস টাইমার', style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            Text(_fmt(_focusLeft), style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _toggleTimer,
              child: Text(_running ? 'থামাও' : 'শুরু করো'),
            ),
            TextButton(
              onPressed: () => setState(() {
                _timer?.cancel();
                _running = false;
                _focusLeft = _focusTotal;
              }),
              child: const Text('রিসেট'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // ভয়েস রিকল
        const Text('ভয়েস রিকল', style: TextStyle(fontWeight: FontWeight.bold)),
        Text('সেরা স্কোর: $_recallBest / ১০০'),
        if (_wordsVisible)
          Text(
            _recallWords.join(' · '),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          )
        else
          const Text('শব্দগুলো দেখে মনে রাখো, তারপর লুকিয়ে নিজে বলো।'),
        Row(
          children: [
            ElevatedButton(
              onPressed: () => setState(() => _wordsVisible = !_wordsVisible),
              child: Text(_wordsVisible ? 'লুকাও' : 'শব্দ দেখো'),
            ),
          ],
        ),
        Row(
          children: [
            const Text('নিজের স্কোর: '),
            Expanded(
              child: Slider(
                value: _recallScore,
                min: 0,
                max: 100,
                divisions: 20,
                label: '${_recallScore.round()}',
                onChanged: (v) => setState(() => _recallScore = v),
              ),
            ),
            Text('${_recallScore.round()}'),
          ],
        ),
        ElevatedButton(
          onPressed: () async {
            await saveRecallAttempt('voice-recall', _recallScore.round());
            setState(() => _recallSaved = true);
            await _loadRecallBest();
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) setState(() => _recallSaved = false);
            });
          },
          child: Text(_recallSaved ? 'জমা হয়েছে ✓' : 'স্কোর জমা করো'),
        ),
        const SizedBox(height: 12),
        // ব্রেন ট্রেনিং
        const Text('ব্রেন ট্রেনিং — সংখ্যা মনে রাখো', style: TextStyle(fontWeight: FontWeight.bold)),
        if (_brainVisible)
          Text(
            _brainNumber,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          )
        else if (_brainNumber.isNotEmpty)
          const Text('সংখ্যাটা লুকানো — মনে করে লিখো।'),
        Row(
          children: [
            ElevatedButton(
              onPressed: _newBrainNumber,
              child: const Text('নতুন সংখ্যা'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _brainInput,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'সংখ্যাটা লিখো'),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _brainNumber.isEmpty
                  ? null
                  : () => setState(() {
                        _brainResult = _brainInput.text.trim() == _brainNumber
                            ? 'ঠিক হয়েছে ✓'
                            : 'হয়নি — ছিল $_brainNumber';
                      }),
              child: const Text('মেলাও'),
            ),
          ],
        ),
        if (_brainResult != null) Text(_brainResult!),
      ],
    );
  }
}

// --- প্রতিফলন + দৈনিক লগ (daily_logs) ---
class ReflectionSection extends StatefulWidget {
  const ReflectionSection({super.key});
  @override
  State<ReflectionSection> createState() => _ReflectionSectionState();
}

class _ReflectionSectionState extends State<ReflectionSection> {
  final _wentWell = TextEditingController();
  final _improve = TextEditingController();
  final _tomorrow = TextEditingController();
  bool _loading = true;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _wentWell.dispose();
    _improve.dispose();
    _tomorrow.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final logs = await dailyLogsFromCloud();
    final today = todayStr();
    final hit = logs.where((l) => l['date'] == today).toList();
    if (mounted) {
      if (hit.isNotEmpty) {
        final r = hit.first['reflection'] as Map<String, dynamic>?;
        _wentWell.text = r?['wentWell'] as String? ?? '';
        _improve.text = r?['improve'] as String? ?? '';
        _tomorrow.text = r?['tomorrow'] as String? ?? '';
      }
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final logs = await dailyLogsFromCloud();
    final today = todayStr();
    final hit = logs.where((l) => l['date'] == today).toList();
    final base = hit.isEmpty
        ? <String, dynamic>{
            'date': today,
            'screenMinutes': 0,
            'sleepHours': 0,
            'reelsFree': false,
            'returned': false,
          }
        : Map<String, dynamic>.from(hit.first)..remove('_rowId');
    base['reflection'] = {
      'wentWell': _wentWell.text,
      'improve': _improve.text,
      'tomorrow': _tomorrow.text,
    };
    await saveDailyLog(base);
    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Text('…');
    return Column(
      children: [
        TextField(
          controller: _wentWell,
          decoration: const InputDecoration(hintText: 'আজ কী ভালো হয়েছে?'),
        ),
        TextField(
          controller: _improve,
          decoration: const InputDecoration(hintText: 'কী ভালো করা যেত?'),
        ),
        TextField(
          controller: _tomorrow,
          decoration: const InputDecoration(hintText: 'আগামীকাল একটা জিনিস…'),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _save,
          child: Text(_saved ? 'জমা হয়েছে ✓' : 'প্রতিফলন জমা করো'),
        ),
      ],
    );
  }
}

// --- আগামীকালের প্রস্তুতি (সবশেষে) ---
class TomorrowPrepSection extends StatefulWidget {
  const TomorrowPrepSection({super.key});
  @override
  State<TomorrowPrepSection> createState() => _TomorrowPrepSectionState();
}

class _TomorrowPrepSectionState extends State<TomorrowPrepSection> {
  final _input = TextEditingController();
  List<Map<String, dynamic>> _tomorrow = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  String get _tomorrowDate => addDaysStr(todayStr(), 1);

  Future<void> _load() async {
    final t = await tasksForDate(_tomorrowDate);
    if (mounted) setState(() => _tomorrow = t);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_tomorrow.isEmpty)
          const Text('আগামীকালের জন্য এখনো কিছু ঠিক হয়নি।')
        else
          for (final t in _tomorrow)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t['title'] as String? ?? ''),
              subtitle: t['time'] != null ? Text(t['time'] as String) : null,
            ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                decoration: const InputDecoration(
                  hintText: 'আগামীকালের একটা কাজ লিখো…',
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                if (_input.text.trim().isEmpty) return;
                await addTask(_tomorrowDate, _input.text.trim());
                _input.clear();
                await _load();
              },
              child: const Text('যোগ করো'),
            ),
          ],
        ),
      ],
    );
  }
}
