// Supabase ক্লায়েন্ট — ওয়েব অ্যাপের মতোই (একই প্রজেক্ট, একই টেবিল)।
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient get supabase => Supabase.instance.client;

/// ওয়েব অ্যাপের মডেল: সব রো-তে owner = 'minhaj', ডেটা `data` jsonb-তে।
const owner = 'minhaj';

/// GitHub লগইন — redirect URL Supabase ড্যাশবোর্ডে যোগ করতে হবে:
/// com.rushd.app://login-callback
Future<void> signInWithGitHub() async {
  await supabase.auth.signInWithOAuth(
    OAuthProvider.github,
    redirectTo: 'com.rushd.app://login-callback',
  );
}

Future<void> signOut() async => supabase.auth.signOut();
