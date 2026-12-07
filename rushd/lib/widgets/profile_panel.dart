// প্রোফাইল প্যানেল (v2.4) — অবতার ট্যাপ করলে খোলে।
// ভেতরে: রিপোর্ট গ্রাফ + চরিত্র বাছাই (পাবলিক বিল্ডে শুধু) + "বের হও" (প্রাইভেটে শুধু)।
// রিওয়ার্ড সিস্টেম পুরোপুরি বাদ; আয়/স্কিল/স্ক্রিন-টাইম শুধু লক্ষ্য ভিউতে।
import 'package:flutter/material.dart';
import '../rushd_supabase.dart';
import '../sections/profile_sections.dart';

Future<void> showProfilePanel(
  BuildContext context, {
  required bool isPublic,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFFDF9F0),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFE15708),
                    child: Text(
                      'র',
                      style: TextStyle(fontSize: 24, color: Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('প্রোফাইল', style: TextStyle(fontSize: 24)),
                ],
              ),
              const SizedBox(height: 16),
              const Text('রিপোর্ট', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 4),
              const ProfileReportSection(),
              if (isPublic) ...[
                const SizedBox(height: 16),
                const CharacterPickerSection(),
              ],
              if (!isPublic) ...[
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    await signOut();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: const Text('বের হও'),
                ),
              ],
              const SizedBox(height: 16),
            ],
          );
        },
      );
    },
  );
}
