// রুশদ — মেন্টর নির্দেশনা (ওয়েব v2.6-এর lib/mentor.ts + MentorChat.tsx-এর পোর্ট)।
// আসল অগ্রগতির উপর ভিত্তি করে: নম্বর ওয়ান হওয়ার পথে কোথায় আছো,
// এরপর কী করতে হবে, কখন উৎসাহ, কখন উদযাপন।
// ফলোয়ার সংখ্যা কখনো লক্ষ্য হিসেবে দেখানো হয় না — অগ্রগতি মাপা হয়
// ধারাবাহিকতা (আপলোড, নামাজ, শেখা, কাজ) দিয়ে। কোনো মডেলের দাবি নেই।
import 'rushd_supabase.dart';
import 'store.dart';

int _asInt(Object? v) => (v as num?)?.toInt() ?? 0;
bool _asBool(Object? v) => v == true;
String _asStr(Object? v) => v?.toString() ?? '';

const _prayerKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

/// বন্ধু/রিপোর্টের জন্য একসাথে লোড করা সব ডেটা।
class MentorData {
  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> prayers;
  final List<Map<String, dynamic>> uploadDays;
  final List<Map<String, dynamic>> learningDays;
  final List<Map<String, dynamic>> dailyLogs;
  final Map<String, int> appLimits;
  final List<Map<String, dynamic>> appUsage;
  final List<Map<String, dynamic>> leads;
  final List<Map<String, dynamic>> income;
  final List<Map<String, dynamic>> dayStates;
  final List<Map<String, dynamic>> distractionLogs;
  final int weeklyTarget;

  const MentorData({
    required this.tasks,
    required this.prayers,
    required this.uploadDays,
    required this.learningDays,
    required this.dailyLogs,
    required this.appLimits,
    required this.appUsage,
    required this.leads,
    required this.income,
    required this.dayStates,
    required this.distractionLogs,
    required this.weeklyTarget,
  });
}

Future<MentorData> loadMentorData() async {
  final results = await Future.wait([
    _rows('tasks'),
    _rows('prayers'),
    _rows('upload_days'),
    _rows('learning_days'),
    _rows('daily_logs'),
    limitsFromCloud(),
    _rows('app_usage'),
    _rows('leads'),
    _rows('income_entries'),
    _rows('day_states'),
    _rows('distraction_logs'),
    weeklyTargetFromCloud(),
  ]);
  return MentorData(
    tasks: results[0] as List<Map<String, dynamic>>,
    prayers: results[1] as List<Map<String, dynamic>>,
    uploadDays: results[2] as List<Map<String, dynamic>>,
    learningDays: results[3] as List<Map<String, dynamic>>,
    dailyLogs: results[4] as List<Map<String, dynamic>>,
    appLimits: results[5] as Map<String, int>,
    appUsage: results[6] as List<Map<String, dynamic>>,
    leads: results[7] as List<Map<String, dynamic>>,
    income: results[8] as List<Map<String, dynamic>>,
    dayStates: results[9] as List<Map<String, dynamic>>,
    distractionLogs: results[10] as List<Map<String, dynamic>>,
    weeklyTarget: results[11] as int,
  );
}

// Supabase থেকে রো পড়া — store.dart-এর _rows এখান থেকে ব্যবহারের জন্য
// একই ফাইলে নেই বলে নিজের কপি (লাইব্রেরি-প্রাইভেট সদস্য অন্য ফাইলে চলে না)।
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

class MentorPart {
  final String key;
  final String label;
  final int score;
  final String detail;
  const MentorPart({
    required this.key,
    required this.label,
    required this.score,
    required this.detail,
  });
}

class Guidance {
  final int numberOneScore;
  final List<MentorPart> parts;
  final String headline;
  final String whereYouStand;
  final String nextAction;
  final String encouragement;
  final bool celebrate;
  final String celebrateText;
  const Guidance({
    required this.numberOneScore,
    required this.parts,
    required this.headline,
    required this.whereYouStand,
    required this.nextAction,
    required this.encouragement,
    required this.celebrate,
    required this.celebrateText,
  });
}

class Stats {
  final int tasksDone;
  final int perfectDays;
  final int streak;
  final int bestStreak;
  const Stats({
    required this.tasksDone,
    required this.perfectDays,
    required this.streak,
    required this.bestStreak,
  });
}

Stats computeStats(MentorData db) {
  final tasksDone = db.tasks.where((t) => _asBool(t['done'])).length;
  final perfectDays =
      db.dayStates.where((d) => _asBool(d['perfectDay'])).length;

  final doneByDate =
      db.tasks.where((t) => _asBool(t['done'])).map((t) => _asStr(t['date'])).toSet();
  var streak = 0;
  var cursor = todayStr();
  if (!doneByDate.contains(cursor)) cursor = addDaysStr(cursor, -1);
  while (doneByDate.contains(cursor)) {
    streak++;
    cursor = addDaysStr(cursor, -1);
  }
  var bestStreak = 0;
  var run = 0;
  String? prev;
  final sorted = doneByDate.toList()..sort();
  for (final d in sorted) {
    if (prev != null && addDaysStr(prev, 1) == d) {
      run++;
    } else {
      run = 1;
    }
    prev = d;
    if (run > bestStreak) bestStreak = run;
  }
  return Stats(
    tasksDone: tasksDone,
    perfectDays: perfectDays,
    streak: streak,
    bestStreak: bestStreak,
  );
}

int _last7Uploads(MentorData db) {
  final today = todayStr();
  var n = 0;
  for (var i = 0; i < 7; i++) {
    final d = addDaysStr(today, -i);
    final u = db.uploadDays.where((x) => x['date'] == d).toList();
    if (u.isNotEmpty && (_asBool(u.first['personal']) || _asBool(u.first['zauqin']))) {
      n++;
    }
  }
  return n;
}

double _last7PrayerRate(MentorData db) {
  final today = todayStr();
  var on = 0;
  var total = 0;
  for (var i = 0; i < 7; i++) {
    final d = addDaysStr(today, -i);
    final p = db.prayers.where((x) => x['date'] == d).toList();
    if (p.isEmpty) continue;
    final vals = _prayerKeys.map((k) => p.first[k]).toList();
    total += vals.where((v) => v != null).length;
    on += vals.where((v) => v == 'ontime').length;
  }
  return total == 0 ? 0 : on / total;
}

double _last7TaskRate(MentorData db) {
  final today = todayStr();
  var done = 0;
  var total = 0;
  for (var i = 0; i < 7; i++) {
    final d = addDaysStr(today, -i);
    final ts = db.tasks.where((t) => t['date'] == d).toList();
    total += ts.length;
    done += ts.where((t) => _asBool(t['done'])).length;
  }
  return total == 0 ? 0 : done / total;
}

int _last7Learning(MentorData db) {
  final today = todayStr();
  var n = 0;
  for (var i = 0; i < 7; i++) {
    if (db.learningDays.any((l) => l['date'] == addDaysStr(today, -i))) n++;
  }
  return n;
}

int _last7Discipline(MentorData db) {
  final today = todayStr();
  // কোনো সিগন্যালই না থাকলে (সীমা নেই, লগ নেই) দিনটাকে "ভালো" ধরা যাবে না —
  // খালি অবস্থায় স্কোর ০ থাকাই সত্যি।
  if (db.appLimits.isEmpty && db.dailyLogs.isEmpty) return 0;
  var good = 0;
  for (var i = 0; i < 7; i++) {
    final d = addDaysStr(today, -i);
    final dl = db.dailyLogs.where((x) => x['date'] == d).toList();
    var over = false;
    for (final e in db.appLimits.entries) {
      final used = db.appUsage
          .where((u) => u['app'] == e.key && u['date'] == d)
          .fold<int>(0, (a, u) => a + _asInt(u['minutes']));
      if (used > e.value) {
        over = true;
        break;
      }
    }
    final reelsFree = dl.isNotEmpty && _asBool(dl.first['reelsFree']);
    if (reelsFree && !over) {
      good++;
    } else if (dl.isEmpty && !over && db.appLimits.isNotEmpty) {
      good++;
    }
  }
  return good;
}

Guidance mentorGuidance(MentorData db) {
  final stats = computeStats(db);
  final target = db.weeklyTarget < 1 ? 1 : db.weeklyTarget;

  final uploads = _last7Uploads(db);
  final taskRate = _last7TaskRate(db);
  final prayerRate = _last7PrayerRate(db);
  final learning = _last7Learning(db);
  final discipline = _last7Discipline(db);

  final uploadScore = (uploads / target).clamp(0.0, 1.0) * 20;
  final taskScore = taskRate * 20;
  final prayerScore = prayerRate * 20;
  final learnScore = (learning / 7).clamp(0.0, 1.0) * 20;
  final disciplineScore = (discipline / 7) * 20;

  final parts = [
    MentorPart(
      key: 'upload',
      label: 'আপলোড ধারাবাহিকতা',
      score: uploadScore.round(),
      detail: 'গত ৭ দিনে $uploads দিন আপলোড (লক্ষ্য সপ্তাহে $target দিন)',
    ),
    MentorPart(
      key: 'task',
      label: 'কাজ শেষের হার',
      score: taskScore.round(),
      detail: 'গত ৭ দিনে ${(taskRate * 100).round()}% কাজ শেষ হয়েছে',
    ),
    MentorPart(
      key: 'prayer',
      label: 'নামাজ সময়মতো',
      score: prayerScore.round(),
      detail: 'গত ৭ দিনে ${(prayerRate * 100).round()}% নামাজ সময়মতো',
    ),
    MentorPart(
      key: 'learn',
      label: 'প্রতিদিন শেখা',
      score: learnScore.round(),
      detail: 'গত ৭ দিনে $learning দিন নতুন কিছু শিখেছো',
    ),
    MentorPart(
      key: 'discipline',
      label: 'মনোযোগ ও নিয়ন্ত্রণ',
      score: disciplineScore.round(),
      detail: 'গত ৭ দিনে $discipline দিন রিলস-মুক্ত ও সীমার ভেতরে',
    ),
  ];

  final numberOneScore = (uploadScore +
          taskScore +
          prayerScore +
          learnScore +
          disciplineScore)
      .round();

  String headline;
  String whereYouStand;
  if (numberOneScore >= 80) {
    headline = 'তুমি নম্বর ওয়ানের গতিতে এগোচ্ছো';
    whereYouStand =
        'ধারাবাহিকতার স্কোর $numberOneScore/১০০ — সেরাদের কাতারে থাকার মতো গতি। এই ধারাটা ধরে রাখলেই তুমি তোমার ক্যাটাগরিতে এক নম্বরে পৌঁছাবে।';
  } else if (numberOneScore >= 50) {
    headline = 'ভালো গতিতে আছো — আরেকটু চাপ দিলেই সেরাদের কাতারে';
    whereYouStand =
        'ধারাবাহিকতার স্কোর $numberOneScore/১০০ — ভিত্তিটা তৈরি। এখন সবচেয়ে দুর্বল জায়গাটায় একটু জোর দিলেই গতি দ্বিগুণ হবে।';
  } else if (numberOneScore >= 25) {
    headline = 'শুরুটা হয়েছে — ধারাবাহিকতাই তোমাকে ওপরে তুলবে';
    whereYouStand =
        'ধারাবাহিকতার স্কোর $numberOneScore/১০০ — নম্বর ওয়ান হওয়া একদিনের কাজ নয়, প্রতিদিনের ছোট ছোট জয়ের ফল। আজ থেকে আবার গুছিয়ে শুরু করো।';
  } else {
    headline = 'আজ থেকে আবার শুরু — ছোট একটা জয় দিয়ে দিনটা বদলে দাও';
    whereYouStand =
        'ধারাবাহিকতার স্কোর $numberOneScore/১০০ — এখনো তেমন ডেটা জমেনি বা গতি কম। চিন্তা নেই: একটা কাজ, একটা নামাজ, একটা নতুন শেখা — আজ এই তিনটেই যথেষ্ট।';
  }

  final sorted = [...parts]..sort((a, b) => a.score.compareTo(b.score));
  final weakest = sorted.first;
  const nextByKey = {
    'upload': 'আজকের ভিডিও/পোস্টটা আপলোড করে ফেলো — কনটেন্টই তোমার আসল অস্ত্র।',
    'task': 'আজকের সবচেয়ে ছোট কাজটা এখনই শেষ করো — গতি ফিরবে।',
    'prayer': 'পরের নামাজটা সময়মতো পড়ো — দিনের ছন্দটা ওখান থেকেই আসে।',
    'learn': 'আজ ১০ মিনিট নতুন কিছু শেখো — ইসলামিক জ্ঞান হোক বা স্কিল।',
    'discipline': 'ফোনটা একটু দূরে রাখো — রিলসে ঢোকার আগে একবার ভাবো, কাজটা বাকি আছে।',
  };
  final nextAction = nextByKey[weakest.key] ?? 'আজকের প্রথম কাজটা শেষ করো।';

  final encouragement = stats.streak >= 7
      ? 'টানা ${stats.streak} দিন ধরে এগোচ্ছো — এই ধারাটাই তোমাকে আলাদা করে।'
      : stats.streak >= 3
          ? 'টানা ${stats.streak} দিন — ভালো ছন্দে আছো, থেমো না।'
          : 'প্রতিদিন একটু একটু করে — এভাবেই এক নম্বর হওয়া যায়।';

  final today = todayStr();
  final perfectToday = db.dayStates
      .any((d) => d['date'] == today && _asBool(d['perfectDay']));
  final celebrate =
      perfectToday || stats.streak == 7 || stats.streak == 30;
  final celebrateText = perfectToday
      ? 'আজ নিখুঁত দিন — সব কাজ শেষ!'
      : stats.streak == 30
          ? 'টানা ৩০ দিন! এটা সত্যিকারের বড় অর্জন।'
          : 'টানা ৭ দিন! ধারাটা ধরে রাখো।';

  return Guidance(
    numberOneScore: numberOneScore,
    parts: parts,
    headline: headline,
    whereYouStand: whereYouStand,
    nextAction: nextAction,
    encouragement: encouragement,
    celebrate: celebrate,
    celebrateText: celebrateText,
  );
}

// --- সাপ্তাহিক পর্যালোচনা ---
class MustChange {
  final String area;
  final String action;
  const MustChange({required this.area, required this.action});
}

class WeeklyReview {
  final int score;
  final List<String> wins;
  final List<MustChange> mustChange;
  final String summary;
  const WeeklyReview({
    required this.score,
    required this.wins,
    required this.mustChange,
    required this.summary,
  });
}

const _weekActions = {
  'upload': 'আগামী সপ্তাহে প্রতিদিন একটা করে আপলোড — ছোট ভিডিও হলেও চলবে, ধারাটাই আসল।',
  'task': 'প্রতিদিন সকালে ৩টা কাজ ঠিক করে নাও, সবচেয়ে ছোটটা দিয়ে শুরু করো।',
  'prayer': 'নামাজের সময় ১০ মিনিট আগে ফোন দূরে রাখো — সময়মতো পড়া সহজ হবে।',
  'learn': 'প্রতিদিন রাতে ১০ মিনিট — একটা আয়াত/হাদিস বা একটা স্কিল টপিক।',
  'discipline': 'রিলসের অ্যাপটা হোম স্ক্রিন থেকে সরিয়ে ফেলো; বদলে রুশদকে সামনে রাখো।',
};

WeeklyReview weeklyReview(MentorData db) {
  final g = mentorGuidance(db);
  final stats = computeStats(db);
  final wins = <String>[];
  final up = _last7Uploads(db);
  if (up >= db.weeklyTarget) {
    wins.add('এই সপ্তাহে আপলোডের লক্ষ্য পূরণ — $up দিন আপলোড করেছো।');
  } else if (up > 0) {
    wins.add('এই সপ্তাহে $up দিন আপলোড করেছো — ধারাটা আছে, আরেকটু চাপ দিলেই লক্ষ্য পূরণ।');
  }
  if (stats.streak >= 3) {
    wins.add('টানা ${stats.streak} দিন কাজের ধারা ধরে রেখেছো।');
  }
  if (stats.perfectDays > 0) {
    wins.add('${stats.perfectDays}টা নিখুঁত দিন — সব কাজ শেষ করেছো।');
  }
  final lr = _last7Learning(db);
  if (lr >= 5) wins.add('৭ দিনে $lr দিন নতুন কিছু শিখেছো — জ্ঞান বাড়ছে।');
  final pr = _last7PrayerRate(db);
  if (pr >= 0.8) {
    wins.add('নামাজ ${(pr * 100).round()}% সময়মতো — চমৎকার শৃঙ্খলা।');
  }
  if (wins.isEmpty) {
    wins.add('এই সপ্তাহের ডেটা এখনো জমছে — প্রতিদিনের ছোট ছোট এন্ট্রিই পরের সপ্তাহের রিভিউকে শক্ত করবে।');
  }
  final sorted = [...g.parts]..sort((a, b) => a.score.compareTo(b.score));
  final mustChange = sorted
      .take(2)
      .map((p) => MustChange(
            area: p.label,
            action: _weekActions[p.key] ?? 'আজ একটা ছোট পদক্ষেপ নাও।',
          ))
      .toList();
  final summary = g.numberOneScore >= 50
      ? 'এই সপ্তাহটা ভালো গেছে — দুর্বল দুটো জায়গা ঠিক করলেই পরের সপ্তাহ আরও ভালো হবে।'
      : 'এই সপ্তাহে গতি কম ছিল — পরের সপ্তাহের একটাই কাজ: নিচের দুটো জায়গায় প্রতিদিন একটু করে এগোনো।';
  return WeeklyReview(
    score: g.numberOneScore,
    wins: wins,
    mustChange: mustChange,
    summary: summary,
  );
}

// --- আপলোড ধারাবাহিকতা (স্ট্রিক) ---
class UploadStreak {
  final int streak;
  final int best;
  const UploadStreak({required this.streak, required this.best});
}

UploadStreak uploadStreak(MentorData db) {
  bool has(String d) {
    final u = db.uploadDays.where((x) => x['date'] == d).toList();
    return u.isNotEmpty &&
        (_asBool(u.first['personal']) || _asBool(u.first['zauqin']));
  }

  var streak = 0;
  var cursor = todayStr();
  if (!has(cursor)) cursor = addDaysStr(cursor, -1);
  while (has(cursor)) {
    streak++;
    cursor = addDaysStr(cursor, -1);
  }
  final dates = db.uploadDays
      .where((u) => _asBool(u['personal']) || _asBool(u['zauqin']))
      .map((u) => _asStr(u['date']))
      .toList()
    ..sort();
  var best = 0;
  var run = 0;
  String? prev;
  for (final d in dates) {
    if (prev != null && addDaysStr(prev, 1) == d) {
      run++;
    } else {
      run = 1;
    }
    prev = d;
    if (run > best) best = run;
  }
  return UploadStreak(streak: streak, best: best);
}

// --- বন্ধুর উত্তর — নিজের ডেটা থেকে, সংক্ষিপ্ত, সরাসরি, বন্ধুর মতো ---
bool _has(String t, List<String> words) =>
    words.any((w) => t.contains(w));

String mentorReply(MentorData db, String text) {
  final today = todayStr();
  final t = text.toLowerCase();
  final todays = db.tasks.where((x) => x['date'] == today).toList();
  final done = todays.where((x) => _asBool(x['done'])).length;
  final missed = todays.where((x) => !_asBool(x['done'])).toList();
  final next = missed.isEmpty ? null : missed.first;
  final g = mentorGuidance(db);
  final stats = computeStats(db);
  final prayerDay = db.prayers.where((p) => p['date'] == today).toList();
  var prayersDone = 0;
  if (prayerDay.isNotEmpty) {
    prayersDone = _prayerKeys
        .map((k) => prayerDay.first[k])
        .where((v) => v == 'ontime' || v == 'late')
        .length;
  }
  final uploadToday = db.uploadDays.where((u) => u['date'] == today).toList();
  final uploaded = uploadToday.isNotEmpty &&
      (_asBool(uploadToday.first['personal']) ||
          _asBool(uploadToday.first['zauqin']));
  final overdue = db.leads
      .where((l) =>
          _asStr(l['followUp']).isNotEmpty &&
          _asStr(l['followUp']).compareTo(today) < 0 &&
          l['callStatus'] != 'confirmed' &&
          l['callStatus'] != 'dropped')
      .toList();
  final toCall =
      db.leads.where((l) => l['callStatus'] == 'callAgain').toList();
  final sorted = [...g.parts]..sort((a, b) => a.score.compareTo(b.score));
  final weakest = sorted.first;
  final monthIncome = db.income
      .where((e) => _asStr(e['month']) == today.substring(0, 7))
      .fold<int>(0, (a, e) => a + _asInt(e['amount']));

  if (_has(t, ['কাজ', 'টাস্ক', 'শেষ', 'পারছি না', 'পারতেছি না', 'আটকে'])) {
    if (done == todays.length && todays.isNotEmpty) {
      return 'আজকের সব কাজ শেষ — দারুণ। কালকের একটা কাজ এখনই ঠিক করে রাখো, সকালে ভাবতে হবে না।';
    }
    if (next != null) {
      return 'আজ $done/${todays.length}টা শেষ। এরপর "${_asStr(next['title'])}" — এটা ২৫ মিনিটে শেষ করো, ফোনটা দূরে রেখে।';
    }
    return 'আজকের কাজ এখনো যোগ হয়নি। সবচেয়ে ছোট একটা কাজ লিখে এখনই শুরু করো।';
  }
  if (_has(t, ['নামাজ', 'নামায', 'ফজর', 'জোহর', 'আসর', 'মাগরিব', 'ইশা'])) {
    if (prayersDone >= 5) return 'আজ ৫ ওয়াক্তই হয়েছে — এই ধারাটাই তোমার শক্তি।';
    return 'আজ নামাজ $prayersDone/৫। পরের ওয়াক্তটা সময়মতো পড়ো — দিনের ছন্দ ওখান থেকেই আসে।';
  }
  if (_has(t, ['আপলোড', 'ভিডিও', 'পোস্ট', 'কনটেন্ট'])) {
    if (uploaded) return 'আজ আপলোড হয়েছে ✓। ধারা ধরে রাখো — টানা ধারাবাহিকতাই তোমাকে এগিয়ে নেবে।';
    return 'আজ আপলোড হয়নি। টানা ${stats.streak} দিনের ধারা — একটা ছোট ভিডিও হলেও আজ আপলোড করে ফেলো।';
  }
  if (_has(t, ['ক্লায়েন্ট', 'কল', 'লিড', 'ফলো'])) {
    if (overdue.isNotEmpty) {
      return '${overdue.length}টা ফলো-আপ পেরিয়ে গেছে — প্রথমে "${_asStr(overdue.first['name'])}"-কে কল করো। একটা কল, দুই মিনিট।';
    }
    if (toCall.isNotEmpty) {
      return 'আবার কল করতে হবে ${toCall.length} জনকে। প্রথমে "${_asStr(toCall.first['name'])}" — আজই সেরে ফেলো।';
    }
    return 'ফলো-আপে কেউ আটকে নেই। নতুন লিড যোগ করলে এখানেই দেখাবে।';
  }
  if (_has(t, ['রিলস', 'ফেসবুক', 'ইউটিউব', 'মনোযোগ', 'ডিসট্রাক্ট', 'সময় নষ্ট'])) {
    return 'রিলসে ঢোকার আগে একটা কাজ শেষ করো — তারপর ২০ মিনিটের সীমা। ফোনটা কাজের সময় অন্য ঘরে রাখো।';
  }
  if (_has(t, ['মন খারাপ', 'ক্লান্ত', 'ভয়', 'হতাশ', 'খারাপ লাগছে', 'ইচ্ছা করছে না'])) {
    return 'ঠিক আছে, এমন দিন আসে। ছোট একটা জয় নাও — একটা নামাজ, বা একটা ছোট কাজ। দিনটা ওখান থেকেই বদলাবে।';
  }
  if (_has(t, ['ঘুম'])) {
    return 'ঘুমটা ঠিক রাখো — রাত ১১টার মধ্যে ঘুমোতে যাও। ঘুম ঠিক থাকলে পরের দিনের কাজও ঠিক থাকে।';
  }
  if (_has(t, ['টাকা', 'আয়', 'ইনকাম'])) {
    return monthIncome > 0
        ? 'এই মাসে আয় $monthIncome টাকা। লক্ষ্য ১ লাখ — ক্লায়েন্টের ফলো-আপগুলো সারলেই এগোবে।'
        : 'এই মাসে আয় এখনো জমা হয়নি। একটা ক্লায়েন্ট কনফার্ম হলেই শুরু হবে।';
  }
  if (_has(t, ['শেখা', 'পড়া', 'জ্ঞান'])) {
    return 'আজ ১০ মিনিট — একটা আয়াত, বা একটা স্কিল টপিক। ছোট করে শুরু করো, ধারাটাই আসল।';
  }
  if (_has(t, ['প্ল্যান', 'কাল', 'আগামীকাল', 'পরিকল্পনা', 'কীভাবে এগোব', 'এগোতে', 'সামনে'])) {
    final tomorrow = addDaysStr(today, 1);
    final tomTasks = db.tasks.where((x) => x['date'] == tomorrow).toList();
    final String first;
    if (overdue.isNotEmpty) {
      first = '১) "${_asStr(overdue.first['name'])}"-কে কল — ফলো-আপ পেরিয়ে গেছে';
    } else if (next != null) {
      first = '১) "${_asStr(next['title'])}" শেষ করা — আজকের বাকি কাজ';
    } else if (tomTasks.isNotEmpty) {
      first = '১) "${_asStr(tomTasks.first['title'])}" — কালকের প্রথম কাজ';
    } else {
      first = '১) কালকের প্রথম কাজটা এখনই ঠিক করে রাখো';
    }
    final second = '২) ${weakest.label} — ${g.nextAction}';
    final third = tomTasks.length > 1
        ? '৩) "${_asStr(tomTasks[1]['title'])}"'
        : '৩) একটা ছোট ভিডিও আপলোড — ধারাটা ধরে রাখো';
    return 'কালকের প্ল্যান, এই ক্রমে:\n$first\n$second\n$third';
  }
  if (_has(t, ['সমস্যা', 'আটকে গেছি', 'আটকে আছি', 'এগোচ্ছে না'])) {
    final over = overdue.isNotEmpty
        ? '${overdue.length}টা ফলো-আপ পেরিয়ে গেছে — ওগুলো আগে সারো। '
        : '';
    return 'সবচেয়ে বড় বাধা: ${weakest.label} (${weakest.score}/২০)। $over${g.nextAction}';
  }
  if (_has(t, ['কী হয়েছে', 'কী হয়নি', 'কেমন গেল', 'আজ কেমন', 'কী হলো'])) {
    final missedTitles =
        missed.take(3).map((m) => _asStr(m['title'])).join(', ');
    final missedPart =
        missed.isNotEmpty ? 'বাকি: $missedTitles। ' : '';
    final overPart = overdue.isNotEmpty
        ? '${overdue.length}টা ফলো-আপ পেরিয়ে গেছে।'
        : 'ফলো-আপে কিছু আটকে নেই।';
    return 'আজ: কাজ $done/${todays.length} শেষ, নামাজ $prayersDone/৫, আপলোড ${uploaded ? 'হয়েছে' : 'হয়নি'}। $missedPart$overPart';
  }
  if (_has(t, ['কী করব', 'পরামর্শ', 'সাজেশন', 'কী করা উচিত', 'কি করব'])) {
    return 'এখন সবচেয়ে দুর্বল জায়গা: ${weakest.label} (${weakest.score}/২০)। ${g.nextAction}';
  }
  // ডিফল্ট — সবচেয়ে দুর্বল জায়গা + পরের কাজ
  if (todays.isEmpty) {
    return 'আজকের কাজ এখনো আসেনি। একটা ছোট কাজ লিখে শুরু করো — আমি পাশে আছি।';
  }
  return 'আজ $done/${todays.length}টা কাজ শেষ, স্কোর ${g.numberOneScore}/১০০। সবচেয়ে দুর্বল: ${weakest.label}। ${g.nextAction}';
}

String openingLine(MentorData db) {
  final today = todayStr();
  final todays = db.tasks.where((x) => x['date'] == today).toList();
  final done = todays.where((x) => _asBool(x['done'])).length;
  final g = mentorGuidance(db);
  if (todays.isEmpty) return 'আজ কী আটকাচ্ছে, বলো — একসাথে ঠিক করি।';
  if (done == todays.length) return 'আজ সব কাজ শেষ — দারুণ। কিছু বলার থাকলে বলো।';
  return 'আজ $done/${todays.length}টা শেষ। কী আটকাচ্ছে, বলো — আমি তোমার ডেটা দেখেই বলছি।';
}
