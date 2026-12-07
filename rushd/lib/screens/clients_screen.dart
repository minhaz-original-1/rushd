// ক্লায়েন্ট — ওয়েব v2.2: এক লাইনে এক লিড (দিনে ~৫০টা দেখা যায়):
// নাম, ফেসবুক আইকন, ট্যাপে ডায়াল প্যাডে যায় এমন সাধারণ টেক্সট নাম্বার;
// নিচে ছোট জায়গায় তিন আইকন: ○ আবার কল / + কনফার্ম / ✕ বাদ।
// পুরনো 'interested' আবার-কল হিসেবে পড়ে।
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../store.dart';

const _statusIcons = {
  'callAgain': '○',
  'confirmed': '+',
  'dropped': '✕',
};

const _statusLabels = {
  'callAgain': 'আবার কল',
  'confirmed': 'কনফার্ম',
  'dropped': 'বাদ',
};

String _normStatus(String s) {
  if (s == 'interested') return 'callAgain';
  if (_statusIcons.containsKey(s)) return s;
  return '';
}

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});
  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  List<Map<String, dynamic>> _leads = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final leads = await leadsFromCloud();
    if (mounted) setState(() {_leads = leads; _loading = false;});
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('ক্লায়েন্ট', style: TextStyle(fontSize: 24)),
        const SizedBox(height: 12),
        if (_loading)
          const Text('…')
        else if (_leads.isEmpty)
          const Text('কোনো লিড নেই।')
        else
          for (final lead in _leads) _LeadCard(lead: lead, onChanged: _load),
      ],
    );
  }
}

class _LeadCard extends StatelessWidget {
  final Map<String, dynamic> lead;
  final Future<void> Function() onChanged;
  const _LeadCard({required this.lead, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final status = _normStatus(lead['callStatus'] as String? ?? '');
    final phone = lead['phone'] as String? ?? '';
    final fb = lead['fb'] as String? ?? '';
    final followUp = lead['followUp'] as String? ?? '';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // এক লাইন: নাম · ফেসবুক · নম্বর
            Row(
              children: [
                Expanded(
                  child: Text(
                    lead['name'] as String? ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (fb.isNotEmpty)
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Text(
                      'f',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () => launchUrl(Uri.parse(fb)),
                  ),
                if (phone.isNotEmpty)
                  GestureDetector(
                    onTap: () => launchUrl(Uri.parse('tel:$phone')),
                    child: Text(
                      phone,
                      style: const TextStyle(
                        fontSize: 15,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
            // ছোট লাইন: ফলো-আপ + তিন আইকন
            Row(
              children: [
                if (followUp.isNotEmpty)
                  Text('ফলো-আপ: $followUp',
                      style: const TextStyle(fontSize: 12)),
                const Spacer(),
                for (final e in _statusIcons.entries)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: const CircleBorder(),
                          backgroundColor: status == e.key
                              ? const Color(0xFFFDEEDE)
                              : null,
                        ),
                        onPressed: () async {
                          // এক চাপে বসে, আবার চাপে উঠে যায়।
                          await setLeadStatus(
                            lead,
                            status == e.key ? '' : e.key,
                          );
                          await onChanged();
                        },
                        child: Tooltip(
                          message: _statusLabels[e.key] ?? '',
                          child: Text(
                            e.value,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
