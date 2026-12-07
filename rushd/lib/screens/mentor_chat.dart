// বন্ধুর চ্যাট — নিজের ডেটা দেখে উত্তর দেয় (ওয়েব v2.6-এর MentorChat.tsx-এর পোর্ট)।
// চ্যাট শুধু এই ডিভাইসে থাকে (SharedPreferences) — কোনো মডেলের দাবি নেই।
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../mentor.dart';
import '../widgets/visual.dart';

const _chatKey = 'rushd-mentor-chat-v1';

const _quickQuestions = [
  'আজ কী করব?',
  'কালকের প্ল্যান',
  'আজ কেমন গেল?',
  'কাজ পারছি না',
  'ক্লায়েন্ট ফলো-আপ',
  'মন খারাপ',
];

class _Msg {
  final String id;
  final String who; // 'me' | 'rushd'
  final String text;
  const _Msg({required this.id, required this.who, required this.text});

  Map<String, dynamic> toJson() => {'id': id, 'who': who, 'text': text};

  static _Msg fromJson(Map<String, dynamic> j) => _Msg(
        id: j['id'] as String? ?? '',
        who: j['who'] as String? ?? 'rushd',
        text: j['text'] as String? ?? '',
      );
}

class MentorChat extends StatefulWidget {
  final MentorData data;
  final Future<MentorData> Function() reload;
  const MentorChat({super.key, required this.data, required this.reload});

  @override
  State<MentorChat> createState() => _MentorChatState();
}

class _MentorChatState extends State<MentorChat> {
  List<_Msg> _msgs = [];
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _uid() =>
      'm-${DateTime.now().millisecondsSinceEpoch}-${DateTime.now().microsecond}';

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_chatKey);
    var msgs = <_Msg>[];
    if (raw != null) {
      try {
        final arr = jsonDecode(raw) as List;
        msgs = arr
            .map((e) => _Msg.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        msgs = [];
      }
    }
    if (msgs.isEmpty) {
      msgs = [
        _Msg(id: _uid(), who: 'rushd', text: openingLine(widget.data)),
      ];
    }
    if (mounted) {
      setState(() {
        _msgs = msgs;
        _loaded = true;
      });
      _scrollToEnd();
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    final keep = _msgs.length > 50 ? _msgs.sublist(_msgs.length - 50) : _msgs;
    await p.setString(
      _chatKey,
      jsonEncode(keep.map((m) => m.toJson()).toList()),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _ask(String text) async {
    final v = text.trim();
    if (v.isEmpty) return;
    setState(() {
      _msgs = [
        ..._msgs,
        _Msg(id: _uid(), who: 'me', text: v),
      ];
    });
    _scrollToEnd();
    final fresh = await widget.reload();
    if (!mounted) return;
    setState(() {
      _msgs = [
        ..._msgs,
        _Msg(id: _uid(), who: 'rushd', text: mentorReply(fresh, v)),
      ];
      if (_msgs.length > 50) _msgs = _msgs.sublist(_msgs.length - 50);
    });
    await _save();
    _scrollToEnd();
  }

  Future<void> _restart() async {
    final fresh = await widget.reload();
    if (!mounted) return;
    setState(() {
      _msgs = [
        _Msg(id: _uid(), who: 'rushd', text: openingLine(fresh)),
      ];
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE15708),
                child: Text('র', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('বন্ধু',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('যা আটকাচ্ছে, বলো',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              TextButton(
                onPressed: _restart,
                child: const Text('নতুন করে শুরু',
                    style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 280,
            child: !_loaded
                ? const Center(child: Text('…'))
                : ListView.builder(
                    controller: _scroll,
                    itemCount: _msgs.length,
                    itemBuilder: (context, i) {
                      final m = _msgs[i];
                      final mine = m.who == 'me';
                      return Align(
                        alignment: mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.72,
                          ),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: mine
                                ? const Color(0xFFE15708)
                                : const Color(0xFFF5EEDD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            m.text,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: mine
                                  ? Colors.white
                                  : const Color(0xFF2B2118),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'লিখো…',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onSubmitted: (v) {
                    _controller.clear();
                    _ask(v);
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final v = _controller.text;
                  _controller.clear();
                  _ask(v);
                },
                child: const Text('পাঠাও'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final q in _quickQuestions)
                InkWell(
                  onTap: () => _ask(q),
                  borderRadius: BorderRadius.circular(999),
                  child: ChipPill(q),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
