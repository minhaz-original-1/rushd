// সিঙ্ক — ওয়েব অ্যাপের টেবিল/শেপের সঙ্গে মিলিয়ে (types.ts দেখো)।
// app_usage: {id, app, date, minutes, createdAt}
// app_limits: {id, app, minutes}
// distraction_logs: {id, date, distractions, trigger, mood, screenMinutes, note, createdAt}
// alarms: {id, time(HH:MM), label, kind, enabled}
import 'package:shared_preferences/shared_preferences.dart';
import 'rushd_supabase.dart';

String todayStr() {
  final n = DateTime.now();
  return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

String newId() => DateTime.now().microsecondsSinceEpoch.toString();

Future<List<Map<String, dynamic>>> _rows(String table) async {
  final res = await supabase
      .from(table)
      .select('id, data')
      .eq('owner', owner)
      .order('created_at', ascending: false);
  return (res as List)
      .map((r) => {...(r['data'] as Map<String, dynamic>), '_rowId': r['id']})
      .toList();
}

Future<void> _upsert(String table, Map<String, dynamic> data) async {
  await supabase.from(table).upsert({
    'id': data['id'],
    'owner': owner,
    'data': data,
  });
}

/// আজকের প্রতি-অ্যাপ মিনিট (Supabase থেকে)।
Future<Map<String, int>> todayUsageFromCloud() async {
  final rows = await _rows('app_usage');
  final today = todayStr();
  final out = <String, int>{};
  for (final r in rows) {
    if (r['date'] == today) {
      out[r['app'] as String] =
          (out[r['app'] as String] ?? 0) + (r['minutes'] as int);
    }
  }
  return out;
}

/// সীমা (app_limits)।
Future<Map<String, int>> limitsFromCloud() async {
  final rows = await _rows('app_limits');
  return {for (final r in rows) r['app'] as String: r['minutes'] as int};
}

/// একদিনের এক অ্যাপের ব্যবহার লগ করো (নেটিভ ট্র্যাকিং থেকে)।
Future<void> logUsage(String app, int minutes) async {
  await _upsert('app_usage', {
    'id': newId(),
    'app': app,
    'date': todayStr(),
    'minutes': minutes,
    'createdAt': DateTime.now().millisecondsSinceEpoch,
  });
}

/// সীমা বসাও/বদলাও।
Future<void> setLimit(String app, int minutes) async {
  final rows = await _rows('app_limits');
  final existing = rows.where((r) => r['app'] == app).toList();
  final id = existing.isEmpty ? newId() : existing.first['id'] as String;
  await _upsert('app_limits', {'id': id, 'app': app, 'minutes': minutes});
}

/// ডিসট্রাকশন লগ।
Future<void> logDistraction({
  required List<String> distractions,
  required String trigger,
  required String mood,
  required int screenMinutes,
  String note = '',
}) async {
  await _upsert('distraction_logs', {
    'id': newId(),
    'date': todayStr(),
    'distractions': distractions,
    'trigger': trigger,
    'mood': mood,
    'screenMinutes': screenMinutes,
    'note': note,
    'createdAt': DateTime.now().millisecondsSinceEpoch,
  });
}

/// অফলাইন ক্যাশে: ব্যবহারের স্ন্যাপশট (নেট না থাকলে জমে, পরে সিঙ্ক)।
Future<void> cachePendingUsage(String app, int minutes) async {
  final p = await SharedPreferences.getInstance();
  final key = 'pending_usage_${todayStr()}_$app';
  await p.setInt(key, (p.getInt(key) ?? 0) + minutes);
}

Future<Map<String, int>> flushPendingUsage() async {
  final p = await SharedPreferences.getInstance();
  final out = <String, int>{};
  for (final k in p.getKeys().where((k) => k.startsWith('pending_usage_'))) {
    final app = k.split('_').last;
    out[app] = p.getInt(k) ?? 0;
    await p.remove(k);
  }
  return out;
}

// --- সকালের ভিউ: আজকের বাকি কাজ, লিড, আপডেট, নামাজ ---

/// আজকের কাজ (বাকি + করা)।
Future<List<Map<String, dynamic>>> tasksToday() async {
  final rows = await _rows('tasks');
  final today = todayStr();
  return rows.where((r) => r['date'] == today).toList();
}

Future<void> toggleTask(Map<String, dynamic> task) async {
  task['done'] = !(task['done'] as bool? ?? false);
  await _upsert('tasks', task);
}

/// লিড (ক্লায়েন্ট) — সব।
Future<List<Map<String, dynamic>>> leadsFromCloud() => _rows('leads');

/// লিড স্ট্যাটাস: '' | 'callAgain' | 'dropped' | 'confirmed'
/// (v2.2: ○ আবার কল / + কনফার্ম / ✕ বাদ — এক লাইনে এক লিড।
/// পুরনো 'interested' আবার-কল হিসেবে পড়ে।)
Future<void> setLeadStatus(Map<String, dynamic> lead, String status) async {
  lead['callStatus'] = status;
  await _upsert('leads', lead);
}

/// শেখা (আমল ট্যাব — নামাজ এখানে নয়, শুধু আজ-এ)।
Future<List<Map<String, dynamic>>> learningDaysFromCloud() =>
    _rows('learning_days');

/// আপলোডের দিন (লক্ষ্য ট্যাবের + / ✕ চিহ্ন)।
Future<List<Map<String, dynamic>>> uploadDaysFromCloud() =>
    _rows('upload_days');

/// আজকের ভিডিও-আপলোড চিহ্ন বদলাও (personal / zauqin)।
Future<void> toggleUploadDay(String field) async {
  final rows = await _rows('upload_days');
  final today = todayStr();
  final existing =
      rows.where((r) => r['date'] == today).toList();
  if (existing.isEmpty) {
    await _upsert('upload_days', {
      'id': newId(),
      'date': today,
      'personal': field == 'personal',
      'zauqin': field == 'zauqin',
      'onTime': null,
    });
  } else {
    final row = existing.first;
    row[field] = !(row[field] as bool? ?? false);
    await supabase.from('upload_days').upsert({
      'id': row['_rowId'],
      'owner': owner,
      'data': {
        'date': row['date'],
        'personal': row['personal'],
        'zauqin': row['zauqin'],
        'onTime': row['onTime'],
      },
    });
  }
}

/// আপডেট (Muse থেকে দৈনিক: ai / trending / evergreen)।
Future<List<Map<String, dynamic>>> updatesFromCloud() async {
  final res = await supabase
      .from('updates')
      .select('*')
      .order('created_at', ascending: false);
  return (res as List).cast<Map<String, dynamic>>();
}

Future<int> unreadUpdatesCount() async {
  final res = await supabase
      .from('updates')
      .select('id')
      .eq('is_read', false);
  return (res as List).length;
}

Future<void> markUpdateRead(String id) async {
  await supabase.from('updates').update({'is_read': true}).eq('id', id);
}

/// সব অপঠিত আপডেট একসাথে পড়া হয়েছে চিহ্নিত করো (আপডেট ভিউ খুললে)।
Future<void> markAllUpdatesRead() async {
  await supabase.from('updates').update({'is_read': true}).eq('is_read', false);
}

/// আজকের নামাজের অবস্থা।
Future<Map<String, dynamic>?> prayersToday() async {
  final rows = await _rows('prayers');
  final today = todayStr();
  final hit = rows.where((r) => r['date'] == today).toList();
  return hit.isEmpty ? null : hit.first;
}

/// স্ক্রিপ্ট তালিকা (read)।
Future<List<Map<String, dynamic>>> scriptsFromCloud() => _rows('scripts');

/// টপিক আইডিয়া (read) — Muse পাঠায়, অ্যাপ দেখায়।
Future<List<Map<String, dynamic>>> topicsFromCloud() => _rows('topics');

/// প্ল্যান দিনগুলো (read)।
Future<List<Map<String, dynamic>>> planDaysFromCloud() => _rows('plan_days');

/// লক্ষ্য অগ্রগতি (read)।
Future<List<Map<String, dynamic>>> goalProgressFromCloud() =>
    _rows('goal_progress');

// --- v2.3: Today/প্রোফাইলের বাড়তি ডেটা ---

String dateStr(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String addDaysStr(String date, int n) {
  final d = DateTime.parse(date);
  return dateStr(d.add(Duration(days: n)));
}

/// যেকোনো দিনের কাজ।
Future<List<Map<String, dynamic>>> tasksForDate(String date) async {
  final rows = await _rows('tasks');
  return rows.where((r) => r['date'] == date).toList();
}

/// নতুন কাজ যোগ করো (দোরেমন বসায়; ইউজার সর্বোচ্চ ১–২টা অতিরিক্ত)।
Future<void> addTask(String date, String title, [String? time]) async {
  await _upsert('tasks', {
    'id': newId(),
    'date': date,
    'title': title,
    'time': time,
    'done': false,
    'createdAt': DateTime.now().millisecondsSinceEpoch,
  });
}

/// গত n দিনের কাজ — প্রতি দিন {date, done, total} (আজ শেষে)।
Future<List<Map<String, dynamic>>> tasksLastDays(int n) async {
  final rows = await _rows('tasks');
  final now = DateTime.now();
  final out = <Map<String, dynamic>>[];
  for (var i = n - 1; i >= 0; i--) {
    final date = dateStr(now.subtract(Duration(days: i)));
    final day = rows.where((r) => r['date'] == date).toList();
    out.add({
      'date': date,
      'done': day.where((t) => t['done'] == true).length,
      'total': day.length,
    });
  }
  return out;
}

/// গত n দিনের নামাজ — প্রতি দিন {date, onTime, total} (আজ শেষে)।
/// onTime = সময়মতো পড়া নামাজের সংখ্যা (৫-এর মধ্যে)।
Future<List<Map<String, dynamic>>> prayersLastDays(int n) async {
  final rows = await _rows('prayers');
  const keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  final now = DateTime.now();
  final out = <Map<String, dynamic>>[];
  for (var i = n - 1; i >= 0; i--) {
    final date = dateStr(now.subtract(Duration(days: i)));
    final hit = rows.where((r) => r['date'] == date).toList();
    var onTime = 0;
    var total = 0;
    if (hit.isNotEmpty) {
      final p = hit.first;
      for (final k in keys) {
        final v = p[k];
        if (v != null) {
          total++;
          if (v == 'ontime') onTime++;
        }
      }
    }
    out.add({'date': date, 'onTime': onTime, 'total': total});
  }
  return out;
}

/// দিনের অবস্থা (নিখুঁত দিনের চিহ্ন) — বন্ধু/রিপোর্টের স্কোরে লাগে।
Future<List<Map<String, dynamic>>> dayStatesFromCloud() =>
    _rows('day_states');

/// সব অ্যাপ-ব্যবহার (গত ৭ দিনের শৃঙ্খলা মাপতে)।
Future<List<Map<String, dynamic>>> appUsageFromCloud() =>
    _rows('app_usage');

/// সাপ্তাহিক আপলোড লক্ষ্য (একক রো; না থাকলে ৫ — ওয়েবের ডিফল্ট)।
Future<int> weeklyTargetFromCloud() async {
  final rows = await _rows('upload_settings');
  if (rows.isEmpty) return 5;
  return (rows.first['weeklyTarget'] as num?)?.toInt() ?? 5;
}

/// দৈনিক লগ (প্রতিফলন + দিনের শেষের তথ্য)।
/// আকৃতি: {date, screenMinutes, sleepHours, reelsFree, returned,
///   reflection: {wentWell, improve, tomorrow}}
Future<List<Map<String, dynamic>>> dailyLogsFromCloud() => _rows('daily_logs');

Future<void> saveDailyLog(Map<String, dynamic> log) async {
  await _upsert('daily_logs', {'id': 'log-${log['date']}', ...log});
}

/// ডিসট্রাকশন লগ (পড়া; লেখা logDistraction দিয়ে)।
Future<List<Map<String, dynamic>>> distractionLogsFromCloud() =>
    _rows('distraction_logs');

/// আয় (শুধু দেখো — এন্ট্রি দোরেমন যোগ করে)।
/// টেবিলের নাম 'income_entries' (ওয়েবের store.ts দেখো) — 'income' বলে
/// কোনো টেবিল নেই, আগের নামে পড়লে খালি আসত।
Future<List<Map<String, dynamic>>> incomeFromCloud() =>
    _rows('income_entries');

/// স্কিল + অনুশীলন (শুধু দেখো)।
Future<List<Map<String, dynamic>>> skillsFromCloud() => _rows('skills');

Future<List<Map<String, dynamic>>> skillPracticeFromCloud() =>
    _rows('skill_practice');

/// রিকল টেস্টের চেষ্টা।
Future<List<Map<String, dynamic>>> recallAttemptsFromCloud() =>
    _rows('recall_attempts');

Future<void> saveRecallAttempt(String topic, int score) async {
  await _upsert('recall_attempts', {
    'id': newId(),
    'topic': topic,
    'notes': '',
    'transcript': '',
    'score': score,
    'mistakes': <String>[],
    'strengths': <String>[],
    'tips': <String>[],
    'createdAt': DateTime.now().millisecondsSinceEpoch,
  });
}
