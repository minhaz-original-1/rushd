// ব্রেক পপআপ — ৫ সেকেন্ডের এড়ানো-যায়-না বিরতি (ওয়েব ScreenTimeGuard-এর
// মতোই)। হাদিস যাচাই করা: সহীহ বুখারী ৬৪১২।
import 'dart:async';
import 'package:flutter/material.dart';

class BreakPopup extends StatefulWidget {
  final VoidCallback onDone;
  const BreakPopup({super.key, required this.onDone});
  @override
  State<BreakPopup> createState() => _BreakPopupState();
}

class _BreakPopupState extends State<BreakPopup> {
  int _left = 5;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) {
        t.cancel();
        setState(() => _left = 0);
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // এড়ানো যাবে না
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF9F0),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'একটু বিরতি নাও — অনেকক্ষণ ধরে এগুলো টিপতেছো।',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 24),
                const Text(
                  'نِعْمَتَانِ مَغْبُونٌ فِيهِمَا كَثِيرٌ مِنَ النَّاسِ، الصِّحَّةُ وَالْفَرَاغُ',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontSize: 22),
                ),
                const SizedBox(height: 12),
                const Text(
                  'দুটি নিয়ামত আছে, যেগুলোর ব্যাপারে অনেক মানুষ ক্ষতিগ্রস্ত: সুস্থতা ও অবসর সময়।',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const Text('সহীহ বুখারী ৬৪১২'),
                const SizedBox(height: 32),
                Text('$_left', style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _left == 0 ? widget.onDone : null,
                  child: const Text('ঠিক আছে'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
