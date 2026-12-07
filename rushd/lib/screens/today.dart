// আজ — v2.4: দিনের পুরো প্রবাহ এক জায়গায়, এই ক্রমে:
// আজকের কাজ → আজকের চিহ্ন (+/✕) → নামাজ → কাউন্টডাউন
// → শেখা (আমল, ছোট সেকশন) → ডিসট্রাকশন চেক-ইন → ফোকাস টুল → প্রতিফলন
// → আগামীকালের প্রস্তুতি (সবশেষে)। অ্যালার্মের কোনো UI নেই।
// সকালে খুললেই বোঝা যাবে আজ কী বাকি — নিজে লিখতে হয় না।
import 'package:flutter/material.dart';
import '../store.dart';
import '../sections/today_sections.dart';

const _prayerLabels = ['ফজর', 'জোহর', 'আসর', 'মাগরিব', 'ইশা'];
const _prayerKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<Map<String, dynamic>> _tasks = [];
  Map<String, dynamic>? _prayers;
  int _unread = 0;
  int _screenMinutes = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await tasksToday();
    final prayers = await prayersToday();
    final unread = await unreadUpdatesCount();
    final usage = await todayUsageFromCloud();
    if (mounted) {
      setState(() {
        _tasks = tasks;
        _prayers = prayers;
        _unread = unread;
        _screenMinutes = usage.values.fold<int>(0, (a, b) => a + b);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((t) => !(t['done'] as bool? ?? false));
    final doneCount = _tasks.length - pending.length;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('আজ', style: TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          // ১. আজকের কাজ আগে
          Text('বাকি কাজ: ${pending.length}', style: const TextStyle(fontSize: 18)),
          if (_loading)
            const Text('…')
          else if (_tasks.isEmpty)
            const Text('আজ কোনো কাজ নেই।')
          else ...[
            LinearProgressIndicator(
              value: _tasks.isEmpty ? 0 : doneCount / _tasks.length,
              backgroundColor: const Color(0xFFEADFC6),
              color: const Color(0xFFE15708),
            ),
            Text('$doneCount/${_tasks.length} শেষ'),
            for (final t in _tasks)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t['title'] as String? ?? ''),
                subtitle: t['time'] != null ? Text(t['time'] as String) : null,
                value: t['done'] as bool? ?? false,
                onChanged: (_) async {
                  await toggleTask(t);
                  await _load();
                },
              ),
          ],
          // ২. আজকের চিহ্ন (+/✕ ভিডিও-আপলোড মার্ক)
          const SectionTitle('আজকের চিহ্ন'),
          const UploadMarksSection(),
          // ৩. নামাজ (চিহ্ন এক জায়গায় — শুধু আজ-এ; অগ্রগতি রিপোর্টে গ্রাফে)
          const SectionTitle('নামাজ'),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < _prayerLabels.length; i++)
                Chip(
                  label: Text(_prayerLabels[i]),
                  backgroundColor:
                      _prayers?[_prayerKeys[i]] == 'ontime'
                          ? const Color(0xFFDDF3D5)
                          : null,
                ),
            ],
          ),
          // ৪. কাউন্টডাউন (এই মাসে আর কয়দিন বাকি)
          const SectionTitle('কাউন্টডাউন'),
          const CountdownSection(),
          // ৫. শেখা (আমল, ছোট সেকশন)
          const SectionTitle('শেখা (আমল)'),
          const LearningSection(),
          // ৬. ডিসট্রাকশন চেক-ইন
          const SectionTitle('ডিসট্রাকশন চেক-ইন'),
          const DistractionSection(),
          // ৮. ফোকাস টুল (টাইমার, ভয়েস রিকল, ব্রেন ট্রেনিং)
          const SectionTitle('ফোকাস টুল'),
          const FocusToolsSection(),
          // ৮. প্রতিফলন + দৈনিক লগ
          const SectionTitle('দিনের শেষে ভাবনা'),
          const ReflectionSection(),
          // ৯. আগামীকালের প্রস্তুতি (সবশেষে)
          const SectionTitle('আগামীকালের প্রস্তুতি'),
          const TomorrowPrepSection(),
          const SizedBox(height: 16),
          if (_unread > 0) Text('নতুন আপডেট: $_unread'),
          Text('স্ক্রিন টাইম: $_screenMinutes মিনিট'),
        ],
      ),
    );
  }
}
