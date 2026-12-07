// নেটিভ ট্র্যাকিং — MethodChannel দিয়ে Kotlin দিকের সঙ্গে কথা বলে।
// UsageStatsManager (দৈনিক প্রতি-অ্যাপ মিনিট) + AccessibilityService
// (রিয়েল-টাইম ফোরগ্রাউন্ড অ্যাপ + Reels শনাক্তকরণ)।
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _ch = MethodChannel('com.rushd.app/tracking');

/// সোশ্যাল অ্যাপ প্যাকেজ — সীমা এগুলোর উপরেই।
const socialPackages = {
  'com.facebook.katana': 'Facebook',
  'com.instagram.android': 'Instagram',
  'com.zhiliaoapp.musically': 'TikTok',
  'com.google.android.youtube': 'YouTube',
};

Future<bool> hasUsageAccess() async =>
    await _ch.invokeMethod<bool>('hasUsageAccess') ?? false;

Future<bool> isAccessibilityEnabled() async =>
    await _ch.invokeMethod<bool>('isAccessibilityEnabled') ?? false;

Future<void> openUsageAccessSettings() =>
    _ch.invokeMethod('openUsageAccessSettings');

Future<void> openAccessibilitySettings() =>
    _ch.invokeMethod('openAccessibilitySettings');

/// আজকের প্রতি-প্যাকেজ মিনিট: {packageName: minutes}
Future<Map<String, int>> getTodayUsage() async {
  final raw = await _ch.invokeMethod<Map>('getTodayUsage');
  if (raw == null) return {};
  return raw.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
}

/// এখন ফোরগ্রাউন্ডে কোন অ্যাপ (প্যাকেজ নাম) — AccessibilityService থেকে।
Future<String?> getForegroundApp() async =>
    await _ch.invokeMethod<String>('getForegroundApp');

Future<void> startTracking() => _ch.invokeMethod('startTracking');
Future<void> stopTracking() => _ch.invokeMethod('stopTracking');

/// সীমা নেটিভ দিকেও লিখে দাও — TrackingService SharedPreferences
/// ("flutter." প্রিফিক্সসহ) থেকে প্যাকেজ-নামে সীমা পড়ে।
/// Supabase-এর সীমা ডিসপ্লে-নামে থাকে (Facebook), সার্ভিস প্যাকেজ-নামে
/// দেখে (com.facebook.katana) — এখানে ম্যাপ করে লেখা হয়।
Future<void> syncLimitsToNative(Map<String, int> limitsByName) async {
  final prefs = await SharedPreferences.getInstance();
  final nameToPkgs = <String, List<String>>{};
  for (final e in socialPackages.entries) {
    nameToPkgs.putIfAbsent(e.value, () => []).add(e.key);
  }
  for (final e in limitsByName.entries) {
    for (final pkg in nameToPkgs[e.key] ?? const <String>[]) {
      await prefs.setInt('limit_$pkg', e.value);
    }
  }
}
