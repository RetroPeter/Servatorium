import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Kleiner Verlauf als Linie mit leicht gefüllter Fläche darunter. Die Höhe richtet sich nach dem
/// größten Wert, mindestens nach [floor], damit ruhige Werte nicht wie starke Ausschläge aussehen.
class Sparkline extends StatelessWidget {
  const Sparkline(this.values, {super.key, this.color = Pal.text, this.height = 28, this.floor = 1});

  final List<double> values;
  final Color color;
  final double height;
  final double floor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: values.length < 2 ? null : CustomPaint(painter: _SparkPainter(values, color, floor)),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color, this.floor);

  final List<double> values;
  final Color color;
  final double floor;

  @override
  void paint(Canvas canvas, Size size) {
    final top = math.max(values.reduce(math.max) * 1.15, floor);
    final step = size.width / (values.length - 1);
    final line = Path();
    for (final (i, v) in values.indexed) {
      final point = Offset(i * step, size.height - v.clamp(0, top) / top * (size.height - 2) - 1);
      i == 0 ? line.moveTo(point.dx, point.dy) : line.lineTo(point.dx, point.dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.12));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.values != values || old.color != color || old.floor != floor;
}
