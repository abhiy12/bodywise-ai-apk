import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

class BCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  const BCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: tint(BW.deep, 0.06), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(children: [
        Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class DemoBadge extends StatelessWidget {
  final String text;
  const DemoBadge({super.key, this.text = 'DEMO DATA'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: tint(BW.amber, 0.2), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF8A5A00))),
    );
  }
}

class Ring extends StatelessWidget {
  final double value; // 0..1
  final Color color;
  final String center;
  final String label;
  final double size;
  const Ring({super.key, required this.value, required this.color, required this.center, required this.label, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(value.clamp(0.0, 1.0), color),
          child: Center(
            child: Text(center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: BW.ink)),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color c;
  _RingPainter(this.v, this.c);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = tint(c, 0.15);
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = c;
    canvas.drawArc(rect, 0, math.pi * 2, false, bg);
    if (v > 0) canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * v, false, fg);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.v != v || old.c != c;
}

class MacroBar extends StatelessWidget {
  final String label;
  final double value, target;
  final Color color;
  const MacroBar({super.key, required this.label, required this.value, required this.target, required this.color});

  @override
  Widget build(BuildContext context) {
    final frac = target <= 0 ? 0.0 : (value / target).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('${value.round()} / ${target.round()} g', style: Theme.of(context).textTheme.bodySmall),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: frac, minHeight: 8, color: color, backgroundColor: tint(color, 0.15)),
        ),
      ]),
    );
  }
}

class BarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final Color color;
  final double? goal;
  const BarChart({super.key, required this.values, required this.labels, required this.color, this.goal});

  @override
  Widget build(BuildContext context) {
    final maxV = [...values, goal ?? 0, 1.0].reduce(math.max);
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final h = 100 * (values[i] / maxV);
          final hit = goal != null && values[i] >= goal!;
          return Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Container(
                width: 18,
                height: h < 4 ? 4 : h,
                decoration: BoxDecoration(
                  color: hit ? color : tint(color, 0.45),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 6),
              Text(labels[i], style: Theme.of(context).textTheme.bodySmall),
            ]),
          );
        }),
      ),
    );
  }
}

class Disclaimer extends StatelessWidget {
  final String text;
  const Disclaimer(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: BW.soft, borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.info_outline, size: 18, color: BW.deep),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5, color: BW.deep))),
      ]),
    );
  }
}
