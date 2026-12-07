// লক্ষ্য ভিউ (v2.4) — হেডারের লক্ষ্য চিপ থেকে খোলে (নিচে কোনো বাটন নেই)।
// শুধু দেখো — লক্ষ্য দোরেমন বসায়। সপ্তাহের পরিকল্পনা (read-only) +
// আয়/স্কিল/স্ক্রিন-টাইম অগ্রগতি — সব এখানেই, আর কোথাও নয়।
import 'package:flutter/material.dart';
import '../sections/plan_section.dart';
import '../sections/profile_sections.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF9F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF9F0),
        elevation: 0,
        title: const Text('লক্ষ্য'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          PlanSection(),
          SizedBox(height: 16),
          Text('অগ্রগতি', style: TextStyle(fontSize: 18)),
          SizedBox(height: 4),
          ProfileProgressSection(),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}
