// আপডেট ভিউ (v2.4) — হেডারের ঘণ্টা আইকন থেকে খোলে (কোনো ট্যাব নেই)।
// সকালের আপডেট + এআই আর্টিকেল + টপিক সাজেশন — একই তালিকা, ক্যাটাগরি চিহ্নসহ।
// খুললেই সব অপঠিত আপডেট পড়া হয়েছে বলে চিহ্নিত হয়;
// লিংক থাকলে "আরও পড়ো" বোতামে পড়া যায়।
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../store.dart';

const _catLabels = {
  'ai': 'এআই',
  'trending': 'ট্রেন্ডিং',
  'evergreen': 'এভারগ্রিন',
};

class UpdatesScreen extends StatefulWidget {
  const UpdatesScreen({super.key});
  @override
  State<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await updatesFromCloud();
    await markAllUpdatesRead();
    if (mounted) setState(() {_items = items; _loading = false;});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF9F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF9F0),
        elevation: 0,
        title: const Text('আপডেট'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading)
            const Text('…')
          else if (_items.isEmpty)
            const Text('এখনো কোনো আপডেট নেই।')
          else
            for (final item in _items)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Chip(
                        label: Text(
                          _catLabels[item['category'] as String? ?? ''] ?? '',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['title'] as String? ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(item['body'] as String? ?? ''),
                      if ((item['url'] as String? ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () async {
                            await launchUrl(
                              Uri.parse(item['url'] as String),
                            );
                          },
                          child: const Text('আরও পড়ো →'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
