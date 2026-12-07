// রুশদ নেটিভ — প্রবেশপথ। UNBUILT / UNVERIFIED (বিল্ড হয়নি)।
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'rushd_supabase.dart';
import 'screens/login_gate.dart';
import 'screens/today.dart';
import 'screens/tracking_screen.dart';
import 'screens/updates_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/clients_screen.dart';
import 'screens/scripts_screen.dart';
import 'screens/friend_screen.dart';
import 'screens/report_screen.dart';
import 'widgets/profile_panel.dart';
import 'store.dart';

const cream = Color(0xFFFDF9F0);
const ink = Color(0xFF2B2118);
const orange = Color(0xFFE15708);

/// পাবলিক বিল্ড (LOCAL মোড, লগইন দেওয়াল নেই, চরিত্র বাছাই যায়) নাকি
/// প্রাইভেট বিল্ড (GitHub লগইন, শুধু রুশদ, "বের হও" আছে)।
/// পাবলিক বিল্ডে: flutter build ... --dart-define=PUBLIC_BUILD=true
const isPublicBuild = bool.fromEnvironment('PUBLIC_BUILD', defaultValue: false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  runApp(const RushdApp());
}

class RushdApp extends StatelessWidget {
  const RushdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'রুশদ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        textTheme: GoogleFonts.notoSerifBengaliTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: ink, displayColor: ink),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: orange,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

/// লগইন থাকলে হোম, না থাকলে GitHub লগইন দেওয়াল।
/// TODO (v2.3): পাবলিক বিল্ডে লগইন দেওয়াল থাকবে না (LOCAL মোড, ওয়েবের মতো) —
/// এখনো AuthGate সব বিল্ডে একই; PUBLIC_BUILD=true দিলেও গেট বসে থাকে।
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = supabase.auth.currentSession;
        if (session == null) return const LoginGate();
        return const Home();
      },
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _tab = 0;
  int _unread = 0;

  static const _pages = [
    TodayScreen(),
    FriendScreen(),
    ClientsScreen(),
    ScriptsScreen(),
    ReportScreen(),
  ];

  // v2.6 — ৫ ট্যাব, ওয়েবের মতোই: আজ, বন্ধু, ক্লায়েন্ট, স্ক্রিপ্ট, রিপোর্ট।
  // ট্র্যাকিং (নেটিভ-শুধু, আসল স্ক্রিন টাইমের জন্য) এখন হেডারের আইকনে;
  // আপডেট = হেডারের ঘণ্টা আইকন (পৃষ্ঠা হিসেবে খোলে);
  // লক্ষ্য = হেডারের চিপ (পৃষ্ঠা হিসেবে খোলে)।
  // ভাঁজ হয়ে গেছে: শেখা (আমল) → আজ; সপ্তাহের পরিকল্পনা + অগ্রগতি → লক্ষ্য;
  // রিওয়ার্ড পুরোপুরি বাদ; অ্যালার্মের কোনো UI নেই।
  static const _labels = [
    'আজ',
    'বন্ধু',
    'ক্লায়েন্ট',
    'স্ক্রিপ্ট',
    'রিপোর্ট',
  ];

  @override
  void initState() {
    super.initState();
    _refreshUnread();
  }

  Future<void> _refreshUnread() async {
    final n = await unreadUpdatesCount();
    if (mounted) setState(() => _unread = n);
  }

  Future<void> _openUpdates() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const UpdatesScreen()),
    );
    await _refreshUnread();
  }

  void _openGoals() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GoalsScreen()),
    );
  }

  void _openTracking() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TrackingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        title: const Text('রুশদ'),
        actions: [
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (_unread > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: orange,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$_unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: 'আপডেট',
            onPressed: _openUpdates,
          ),
          TextButton(
            onPressed: _openGoals,
            child: const Text('লক্ষ্য'),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            tooltip: 'ট্র্যাকিং',
            onPressed: _openTracking,
          ),
          IconButton(
            icon: const CircleAvatar(
              backgroundColor: orange,
              child: Text('র', style: TextStyle(color: Colors.white)),
            ),
            tooltip: 'প্রোফাইল',
            onPressed: () => showProfilePanel(
              context,
              isPublic: isPublicBuild,
            ),
          ),
        ],
      ),
      body: SafeArea(child: _pages[_tab]),
      bottomNavigationBar: Container(
        color: cream,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < _labels.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(_labels[i]),
                    selected: _tab == i,
                    selectedColor: const Color(0xFFFDEEDE),
                    onSelected: (_) => setState(() => _tab = i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
