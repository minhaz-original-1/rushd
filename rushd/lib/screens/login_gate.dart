// GitHub লগইন দেওয়াল — শুধু লোগো + বাটন (ব্যাখ্যার লেখা নেই)।
import 'package:flutter/material.dart';
import '../main.dart';
import '../rushd_supabase.dart';

class LoginGate extends StatefulWidget {
  const LoginGate({super.key});
  @override
  State<LoginGate> createState() => _LoginGateState();
}

class _LoginGateState extends State<LoginGate> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('রুশদ', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          try {
                            await signInWithGitHub();
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                  child: Text(
                    _busy ? 'GitHub-এ যাচ্ছি…' : 'GitHub দিয়ে লগইন করো',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
