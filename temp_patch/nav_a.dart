import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'pulse_icons.dart';

class NavIcons {
  static const String today = 'today';
  static const String diary = 'diary';
  static const String wardrobe = 'wardrobe';
  static const String rewards = 'rewards';
  static const String settings = 'settings';

  static const List<String> all = [
    today,
    diary,
    wardrobe,
    rewards,
    settings,
  ];
}

class NavIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  final bool glow;

  const NavIcon(
    this.name, {
    super.key,
    this.size = 28,
    this.color,
    this.glow = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NavIconPainter(name: name, color: color, glow: glow),
      ),
    );
  }
}

class _NavIconPainter extends CustomPainter {
  final String name;
  final Color? color;
  final bool glow;

  const _NavIconPainter({required this.name, this.color, this.glow = true});

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;
    final base = color ?? kPulseIconPrimary;
    final light = color == null
        ? kPulseIconSecondary
        : Color.lerp(color, Colors.white, 0.4)!;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100);
    final ink = _Ink(canvas, base: base, light: light, glow: glow);
    switch (name) {
      case NavIcons.today:
        _today(ink);
        break;
      case NavIcons.diary:
        _diary(ink);
        break;
      case NavIcons.wardrobe:
        _wardrobe(ink);
        break;
      case NavIcons.rewards:
        _rewards(ink);
        break;
      case NavIcons.settings:
        _settings(ink);
        break;
      default:
        _fallback(ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NavIconPainter oldDelegate) {
    return oldDelegate.name != name ||
        oldDelegate.color != color ||
        oldDelegate.glow != glow;
  }
}

class _Ink {
  final Canvas canvas;
  final Color base;
  final Color light;
  final bool glow;
  late final Shader _lineShader;
  late final Shader _fillShader;

  _Ink(
    this.canvas, {
    required this.base,
    required this.light,
    required this.glow,
  }) {
    _lineShader = ui.Gradient.linear(
      const Offset(14, 8),
      const Offset(86, 92),
      [light, base],
    );
    _fillShader = ui.Gradient.linear(
      const Offset(14, 8),
      const Offset(86, 92),
      [light.withValues(alpha: 0.22), base.withValues(alpha: 0.08)],
    );
  }

  Paint _strokePaint(double width) => Paint()
    ..shader = _lineShader
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _glowPaint(double width) => Paint()
    ..color = light.withValues(alpha: 0.38)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width * 2.1
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.2);

  Paint _fillPaint() => Paint()
    ..shader = _fillShader
    ..style = PaintingStyle.fill;

  void outline(
    Path path, {
    double width = 4.4,
    bool fill = true,
    bool halo = true,
  }) {
    if (fill) canvas.drawPath(path, _fillPaint());
    if (glow && halo) canvas.drawPath(path, _glowPaint(width));
    canvas.drawPath(path, _strokePaint(width));
  }

  void line(
    double x1,
    double y1,
    double x2,
    double y2, {
    double width = 4.4,
    bool halo = true,
  }) {
    final path = Path()
      ..moveTo(x1, y1)
      ..lineTo(x2, y2);
    outline(path, width: width, fill: false, halo: halo);
  }

  void detail(
    Path path, {
    double width = 3.4,
    bool halo = false,
  }) {
    outline(path, width: width, fill: false, halo: halo);
  }

  void rrect(
    Rect rect,
    double radius, {
    double width = 4.4,
    bool fill = true,
    bool halo = true,
  }) {
    outline(
      Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius))),
      width: width,
      fill: fill,
      halo: halo,
    );
  }

  void circle(
    double cx,
    double cy,
    double r, {
    double width = 4.4,
    bool fill = true,
    bool halo = true,
  }) {
    outline(
      Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
      width: width,
      fill: fill,
      halo: halo,
    );
  }

  void dot(double x, double y, double r) {
    canvas.drawCircle(
      Offset(x, y),
      r,
      Paint()
        ..shader = _lineShader
        ..style = PaintingStyle.fill,
    );
  }

  void sparkle(double x, double y, double r) {
    final path = Path()
      ..moveTo(x, y - r)
      ..quadraticBezierTo(x + r * 0.2, y - r * 0.2, x + r, y)
      ..quadraticBezierTo(x + r * 0.2, y + r * 0.2, x, y + r)
      ..quadraticBezierTo(x - r * 0.2, y + r * 0.2, x - r, y)
      ..quadraticBezierTo(x - r * 0.2, y - r * 0.2, x, y - r)
      ..close();
    outline(path, width: 2.8, halo: false);
  }

  void mirror(void Function() draw) {
    canvas.save();
    canvas.translate(100, 0);
    canvas.scale(-1, 1);
    draw();
    canvas.restore();
  }
}
