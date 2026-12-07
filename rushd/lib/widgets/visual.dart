// ভিজ্যুয়াল উপাদান — ওয়েব v2.6-এর গ্লাস/প্রিমিয়াম চেহারার নেটিভ রূপ:
// ক্রিম পটভূমিতে সাদা কাচের কার্ড, কমলা অ্যাকসেন্ট, গোল রিং ও বার।
import 'dart:math' as math;
import 'package:flutter/material.dart';

const creamDeep = Color(0xFFEADFC6);
const glassBorder = Color(0xFFEADFC6);

/// কাচের কার্ড — সাদা, হালকা স্বচ্ছ, নরম ছায়া, গোল কোণা।
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// অগ্রগতির গোল রিং — মাঝখানে যেকোনো উইজেট (সংখ্যা/লেখা) বসে।
class ProgressRing extends StatelessWidget {
  final int value;
  final int total;
  final double size;
  final double stroke;
  final Color color;
  final Widget? center;
  const ProgressRing({
    super.key,
    required this.value,
    required this.total,
    this.size = 86,
    this.stroke = 9,
    required this.color,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    final frac = total <= 0 ? 0.0 : (value / total).clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(frac: frac, stroke: stroke, color: color),
        child: Center(child: center),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double frac;
  final double stroke;
  final Color color;
  _RingPainter({
    required this.frac,
    required this.stroke,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    final bg = Paint()
      ..color = color.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, bg);
    if (frac > 0) {
      final fg = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * frac,
        false,
        fg,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.frac != frac || old.color != color || old.stroke != stroke;
}

/// লেবেল + বার + "done/total" — এক সারি।
class BarRow extends StatelessWidget {
  final String label;
  final int done;
  final int total;
  final Color color;
  const BarRow({
    super.key,
    required this.label,
    required this.done,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final frac = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            Text('$done/$total',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 2),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: frac,
            minHeight: 8,
            backgroundColor: const Color(0xFFEADFC6),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

/// ছোট গোল চিপ (তথ্য-ট্যাগ)।
class ChipPill extends StatelessWidget {
  final String label;
  final Color? background;
  final Color? foreground;
  const ChipPill(
    this.label, {
    super.key,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? const Color(0xFFFDEEDE),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: foreground ?? const Color(0xFF2B2118),
        ),
      ),
    );
  }
}
