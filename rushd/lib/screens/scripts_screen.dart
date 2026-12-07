// স্ক্রিপ্ট — তালিকা (read, v1)।
import 'package:flutter/material.dart';
import '../store.dart';

class ScriptsScreen extends StatefulWidget {
  const ScriptsScreen({super.key});
  @override
  State<ScriptsScreen> createState() => _ScriptsScreenState();
}

class _ScriptsScreenState extends State<ScriptsScreen> {
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _topics = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await scriptsFromCloud();
    final topics = await topicsFromCloud();
    if (mounted) {
      setState(() {
        _items = items;
        _topics = topics;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('স্ক্রিপ্ট', style: TextStyle(fontSize: 24)),
        const SizedBox(height: 12),
        if (_loading)
          const Text('…')
        else ...[
          const Text('টপিক আইডিয়া', style: TextStyle(fontSize: 18)),
          if (_topics.isEmpty)
            const Text('কোনো টপিক নেই।')
          else
            for (final t in _topics)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t['title'] as String? ?? ''),
                subtitle:
                    t['note'] != null ? Text(t['note'] as String) : null,
              ),
          const SizedBox(height: 12),
          const Text('স্ক্রিপ্ট', style: TextStyle(fontSize: 18)),
          if (_items.isEmpty)
            const Text('কোনো স্ক্রিপ্ট নেই।')
          else
            for (final s in _items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s['topic'] as String? ?? ''),
                trailing: Text(s['stage'] as String? ?? ''),
              ),
        ],
      ],
    );
  }
}
