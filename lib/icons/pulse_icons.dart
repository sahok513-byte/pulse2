import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Base accent of the Pulse icon family.
const Color kPulseIconPrimary = Color(0xFF9D4EDD);

/// Light accent used for the bright end of the icon gradients.
const Color kPulseIconSecondary = Color(0xFFC77DFF);

/// Icon keys for the hand painted Pulse icon set.
class PulseIcons {
  static const String skirt = 'skirt';
  static const String dress = 'dress';
  static const String heels = 'heels';
  static const String stockings = 'stockings';
  static const String corset = 'corset';
  static const String lingerie = 'lingerie';
  static const String bra = 'bra';
  static const String panties = 'panties';
  static const String wig = 'wig';
  static const String makeup = 'makeup';
  static const String necklace = 'necklace';
  static const String collar = 'collar';
  static const String cuffs = 'cuffs';
  static const String blindfold = 'blindfold';
  static const String chastityBelt = 'chastity_belt';
  static const String plug = 'plug';
  static const String dildo = 'dildo';
  static const String vibrator = 'vibrator';
  static const String gag = 'gag';
  static const String flogger = 'flogger';
  static const String cage = 'cage';
  static const String maidCostume = 'maid_costume';
  static const String bunny = 'bunny';
  static const String cat = 'cat';
  static const String mirror = 'mirror';
  static const String candle = 'candle';
  static const String lock = 'lock';

  /// Every key of the set, in display order.
  static const List<String> all = [
    skirt,
    dress,
    heels,
    stockings,
    corset,
    lingerie,
    bra,
    panties,
    wig,
    makeup,
    necklace,
    collar,
    cuffs,
    blindfold,
    chastityBelt,
    plug,
    dildo,
    vibrator,
    gag,
    flogger,
    cage,
    maidCostume,
    bunny,
    cat,
    mirror,
    candle,
    lock,
  ];
}

/// A line icon of the Pulse set.
///
/// [name] is one of the keys in [PulseIcons.all]. Unknown keys draw a
/// neutral sparkle. [color] overrides the violet gradient; [glow] turns the
/// soft outer glow on or off.
class PulseIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  final bool glow;

  const PulseIcon(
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
        painter: _PulseIconPainter(name: name, color: color, glow: glow),
      ),
    );
  }
}

class _PulseIconPainter extends CustomPainter {
  final String name;
  final Color? color;
  final bool glow;

  const _PulseIconPainter({required this.name, this.color, this.glow = true});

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
    _drawIcon(name, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PulseIconPainter oldDelegate) {
    return oldDelegate.name != name ||
        oldDelegate.color != color ||
        oldDelegate.glow != glow;
  }
}

void _drawIcon(String name, _Ink i) {
  switch (name) {
    case PulseIcons.skirt:
      _skirt(i);
      break;
    case PulseIcons.dress:
      _dress(i);
      break;
    case PulseIcons.heels:
      _heels(i);
      break;
    case PulseIcons.stockings:
      _stockings(i);
      break;
    case PulseIcons.corset:
      _corset(i);
      break;
    case PulseIcons.lingerie:
      _lingerie(i);
      break;
    case PulseIcons.bra:
      _bra(i);
      break;
    case PulseIcons.panties:
      _panties(i);
      break;
    case PulseIcons.wig:
      _wig(i);
      break;
    case PulseIcons.makeup:
      _makeup(i);
      break;
    case PulseIcons.necklace:
      _necklace(i);
      break;
    case PulseIcons.collar:
      _collar(i);
      break;
    case PulseIcons.cuffs:
      _cuffs(i);
      break;
    case PulseIcons.blindfold:
      _blindfold(i);
      break;
    case PulseIcons.chastityBelt:
      _chastityBelt(i);
      break;
    case PulseIcons.plug:
      _plug(i);
      break;
    case PulseIcons.dildo:
      _dildo(i);
      break;
    case PulseIcons.vibrator:
      _vibrator(i);
      break;
    case PulseIcons.gag:
      _gag(i);
      break;
    case PulseIcons.flogger:
      _flogger(i);
      break;
    case PulseIcons.cage:
      _cage(i);
      break;
    case PulseIcons.maidCostume:
      _maidCostume(i);
      break;
    case PulseIcons.bunny:
      _bunny(i);
      break;
    case PulseIcons.cat:
      _cat(i);
      break;
    case PulseIcons.mirror:
      _mirror(i);
      break;
    case PulseIcons.candle:
      _candle(i);
      break;
    case PulseIcons.lock:
      _lock(i);
      break;
    default:
      _fallback(i);
  }
}

/// Drawing helper. All coordinates are in a 100 x 100 box.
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

  void oval(
    double cx,
    double cy,
    double rx,
    double ry, {
    double width = 4.4,
    bool fill = true,
    bool halo = true,
  }) {
    outline(
      Path()..addOval(
        Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
      ),
      width: width,
      fill: fill,
      halo: halo,
    );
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

  void arc(
    double cx,
    double cy,
    double r,
    double start,
    double sweep, {
    double width = 4.4,
    bool halo = true,
  }) {
    outline(
      Path()..addArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        start,
        sweep,
      ),
      width: width,
      fill: false,
      halo: halo,
    );
  }

  /// Small solid pearl used for studs, tips and eyes.
  void dot(double x, double y, double r) {
    canvas.drawCircle(
      Offset(x, y),
      r,
      Paint()
        ..shader = _lineShader
        ..style = PaintingStyle.fill,
    );
  }

  /// Draws [draw] mirrored across the vertical axis x = 50.
  void mirror(void Function() draw) {
    canvas.save();
    canvas.translate(100, 0);
    canvas.scale(-1, 1);
    draw();
    canvas.restore();
  }
}

// ---------- CLOTHING ----------

void _skirt(_Ink i) {
  final body = Path()
    ..moveTo(32, 30)
    ..lineTo(68, 30)
    ..lineTo(85, 77)
    ..quadraticBezierTo(87, 84, 79, 84)
    ..lineTo(21, 84)
    ..quadraticBezierTo(13, 84, 15, 77)
    ..close();
  i.outline(body);
  i.rrect(const Rect.fromLTWH(30, 17, 40, 12), 4.5);
  i.line(39, 34, 34, 80, halo: false);
  i.line(50, 34, 50, 80, halo: false);
  i.line(61, 34, 66, 80, halo: false);
}

void _dress(_Ink i) {
  final body = Path()
    ..moveTo(38, 13)
    ..lineTo(39, 27)
    ..quadraticBezierTo(39, 31, 37, 35)
    ..cubicTo(35, 39, 35, 43, 37, 47)
    ..lineTo(20, 75)
    ..quadraticBezierTo(15, 84, 26, 85)
    ..lineTo(74, 85)
    ..quadraticBezierTo(85, 84, 80, 75)
    ..lineTo(63, 47)
    ..cubicTo(65, 43, 65, 39, 63, 35)
    ..quadraticBezierTo(61, 31, 61, 27)
    ..lineTo(62, 13);
  i.outline(body);
  final neck = Path()
    ..moveTo(40, 28)
    ..quadraticBezierTo(50, 37, 60, 28);
  i.outline(neck, fill: false, halo: false);
  i.line(37, 47, 63, 47, halo: false);
  i.line(42, 52, 36, 80, halo: false);
  i.line(58, 52, 64, 80, halo: false);
}

void _heels(_Ink i) {
  final shoe = Path()
    ..moveTo(31, 40)
    ..cubicTo(41, 36, 53, 41, 59, 50)
    ..cubicTo(65, 59, 74, 64, 84, 64)
    ..cubicTo(89, 64, 92, 68, 89, 73)
    ..cubicTo(83, 79, 70, 79, 59, 75)
    ..cubicTo(51, 72, 45, 70, 38, 69)
    ..lineTo(37, 86)
    ..cubicTo(37, 89, 35, 90, 32, 90)
    ..lineTo(28, 90)
    ..cubicTo(25, 90, 24, 88, 25, 85)
    ..lineTo(27, 66)
    ..cubicTo(24, 58, 23, 48, 31, 40)
    ..close();
  i.outline(shoe);
  final opening = Path()
    ..moveTo(33, 47)
    ..cubicTo(40, 48, 46, 53, 50, 60);
  i.outline(opening, fill: false, halo: false);
  i.dot(74, 68, 2.2);
}

void _stockings(_Ink i) {
  void leg() {
    final body = Path()
      ..moveTo(59, 26)
      ..lineTo(73, 26)
      ..lineTo(72, 64)
      ..cubicTo(72, 69, 74, 72, 79, 74)
      ..lineTo(86, 77)
      ..cubicTo(90, 79, 90, 86, 84, 86)
      ..lineTo(68, 86)
      ..cubicTo(62, 86, 59, 82, 59, 76)
      ..close();
    i.outline(body);
    i.rrect(const Rect.fromLTWH(58, 14, 16, 12), 4);
    i.dot(62.5, 20, 1.4);
    i.dot(66.5, 20, 1.4);
    i.dot(70.5, 20, 1.4);
  }

  leg();
  i.mirror(leg);
}

void _corset(_Ink i) {
  final body = Path()
    ..moveTo(30, 16)
    ..cubicTo(38, 11, 45, 14, 50, 22)
    ..cubicTo(55, 14, 62, 11, 70, 16)
    ..cubicTo(73, 24, 70, 32, 66, 40)
    ..cubicTo(63, 46, 62, 52, 64, 58)
    ..cubicTo(66, 64, 70, 70, 74, 76)
    ..quadraticBezierTo(76, 80, 71, 80)
    ..lineTo(29, 80)
    ..quadraticBezierTo(24, 80, 26, 76)
    ..cubicTo(30, 70, 34, 64, 36, 58)
    ..cubicTo(38, 52, 37, 46, 34, 40)
    ..cubicTo(30, 32, 27, 24, 30, 16)
    ..close();
  i.outline(body);
  i.line(40, 36, 38, 74, halo: false);
  i.line(60, 36, 62, 74, halo: false);
  for (final y in [34.0, 46.0, 58.0]) {
    i.line(45, y, 55, y + 8, halo: false, width: 3.8);
    i.line(55, y, 45, y + 8, halo: false, width: 3.8);
  }
}

void _lingerie(_Ink i) {
  final cup = Path()
    ..moveTo(24, 24)
    ..cubicTo(30, 20, 42, 21, 48, 28)
    ..lineTo(48, 34)
    ..cubicTo(46, 41, 40, 45, 34, 45)
    ..cubicTo(26, 45, 20, 34, 24, 24)
    ..close();
  i.outline(cup);
  i.mirror(() => i.outline(cup));
  i.line(31, 21, 35, 7);
  i.mirror(() => i.line(31, 21, 35, 7));
  final bow = Path()
    ..moveTo(50, 27)
    ..cubicTo(46, 23, 42, 25, 44, 29)
    ..cubicTo(46, 31, 49, 29, 50, 27);
  i.outline(bow, fill: false, halo: false, width: 3.4);
  i.mirror(() => i.outline(bow, fill: false, halo: false, width: 3.4));
  final panties = Path()
    ..moveTo(30, 58)
    ..cubicTo(42, 55, 58, 55, 70, 58)
    ..cubicTo(71, 66, 68, 72, 62, 78)
    ..cubicTo(57, 82, 54, 86, 52, 89)
    ..quadraticBezierTo(50, 91, 48, 89)
    ..cubicTo(46, 86, 43, 82, 38, 78)
    ..cubicTo(32, 72, 29, 66, 30, 58)
    ..close();
  i.outline(panties);
  final waist = Path()
    ..moveTo(32, 64)
    ..cubicTo(43, 61.5, 57, 61.5, 68, 64);
  i.outline(waist, fill: false, halo: false, width: 3.6);
}

void _bra(_Ink i) {
  final cup = Path()
    ..moveTo(25, 30)
    ..cubicTo(31, 23, 43, 24, 50, 33)
    ..lineTo(50, 45)
    ..cubicTo(49, 54, 43, 59, 35, 59)
    ..cubicTo(25, 59, 19, 41, 25, 30)
    ..close();
  i.outline(cup);
  i.mirror(() => i.outline(cup));
  i.line(34, 25, 39, 9);
  i.mirror(() => i.line(34, 25, 39, 9));
  final band = Path()
    ..moveTo(29, 58)
    ..cubicTo(37, 66, 63, 66, 71, 58);
  i.outline(band, fill: false, halo: false);
  i.dot(46.5, 36, 2.2);
  i.dot(53.5, 36, 2.2);
}

void _panties(_Ink i) {
  final body = Path()
    ..moveTo(26, 26)
    ..cubicTo(42, 21, 58, 21, 74, 26)
    ..cubicTo(77, 36, 72, 46, 64, 54)
    ..cubicTo(58, 60, 54, 68, 52, 80)
    ..quadraticBezierTo(50, 84, 48, 80)
    ..cubicTo(46, 68, 42, 60, 36, 54)
    ..cubicTo(28, 46, 23, 36, 26, 26)
    ..close();
  i.outline(body);
  final waist = Path()
    ..moveTo(27, 33)
    ..cubicTo(42, 28, 58, 28, 73, 33);
  i.outline(waist, fill: false, halo: false, width: 3.6);
  final bow = Path()
    ..moveTo(50, 26)
    ..cubicTo(46, 22, 42, 24, 44, 28)
    ..cubicTo(46, 30, 49, 28, 50, 26);
  i.outline(bow, fill: false, halo: false, width: 3.4);
  i.mirror(() => i.outline(bow, fill: false, halo: false, width: 3.4));
  i.dot(50, 26, 2.2);
}

// ---------- BEAUTY AND ACCESSORIES ----------

void _wig(_Ink i) {
  final outer = Path()
    ..moveTo(50, 12)
    ..cubicTo(31, 12, 18, 26, 18, 44)
    ..cubicTo(18, 54, 14, 62, 16, 72)
    ..cubicTo(18, 82, 26, 90, 33, 86)
    ..cubicTo(36, 84, 35, 78, 36, 74)
    ..lineTo(64, 74)
    ..cubicTo(65, 78, 64, 84, 67, 86)
    ..cubicTo(74, 90, 82, 82, 84, 72)
    ..cubicTo(86, 62, 82, 54, 82, 44)
    ..cubicTo(82, 26, 69, 12, 50, 12)
    ..close();
  i.outline(outer);
  final face = Path()
    ..moveTo(50, 31)
    ..cubicTo(40, 31, 33, 40, 34, 50)
    ..cubicTo(35, 58, 42, 64, 50, 64)
    ..cubicTo(58, 64, 65, 58, 66, 50)
    ..cubicTo(67, 40, 60, 31, 50, 31)
    ..close();
  i.outline(face);
  final bangs = Path()
    ..moveTo(36, 42)
    ..cubicTo(43, 36, 57, 36, 64, 42);
  i.outline(bangs, fill: false, halo: false, width: 3.6);
  final strandL = Path()
    ..moveTo(26, 46)
    ..cubicTo(22, 57, 22, 68, 27, 80);
  i.outline(strandL, fill: false, halo: false, width: 3.6);
  final strandR = Path()
    ..moveTo(74, 46)
    ..cubicTo(78, 57, 78, 68, 73, 80);
  i.outline(strandR, fill: false, halo: false, width: 3.6);
}

void _makeup(_Ink i) {
  final bullet = Path()
    ..moveTo(42, 44)
    ..lineTo(42, 27)
    ..cubicTo(42, 23, 44, 21, 47, 19)
    ..lineTo(55, 13)
    ..cubicTo(58, 11, 61, 13, 61, 17)
    ..lineTo(61, 44)
    ..close();
  i.outline(bullet);
  i.rrect(const Rect.fromLTWH(38, 44, 28, 10), 3);
  i.rrect(const Rect.fromLTWH(33, 54, 34, 12), 4);
  final base = Path()
    ..moveTo(36, 66)
    ..lineTo(64, 66)
    ..lineTo(64, 84)
    ..quadraticBezierTo(64, 90, 58, 90)
    ..lineTo(42, 90)
    ..quadraticBezierTo(36, 90, 36, 84)
    ..close();
  i.outline(base);
  i.line(47, 27, 47, 39, halo: false, width: 3.4);
  i.line(78, 12, 78, 28, width: 3.6);
  i.line(70, 20, 86, 20, width: 3.6);
  i.dot(78, 20, 2.4);
}

void _necklace(_Ink i) {
  final chain = Path()
    ..moveTo(20, 22)
    ..cubicTo(26, 52, 38, 64, 50, 66)
    ..cubicTo(62, 64, 74, 52, 80, 22);
  i.outline(chain, fill: false);
  final gem = Path()
    ..moveTo(50, 64)
    ..lineTo(61, 74)
    ..lineTo(50, 90)
    ..lineTo(39, 74)
    ..close();
  i.outline(gem);
  i.line(39, 74, 61, 74, halo: false);
  i.line(50, 64, 50, 90, halo: false);
  i.circle(20, 22, 3.2, halo: false);
  i.circle(80, 22, 3.2, halo: false);
}

void _collar(_Ink i) {
  final band = Path()
    ..moveTo(16, 40)
    ..cubicTo(32, 26, 68, 26, 84, 40)
    ..cubicTo(86, 42, 86, 46, 84, 48)
    ..cubicTo(68, 38, 32, 38, 16, 48)
    ..cubicTo(14, 46, 14, 42, 16, 40)
    ..close();
  i.outline(band);
  i.line(50, 40, 50, 49.5, halo: false);
  i.circle(50, 58, 9);
  i.dot(34, 35, 2.0);
  i.dot(66, 35, 2.0);
  i.dot(42, 32.5, 2.0);
  i.dot(58, 32.5, 2.0);
}

void _cuffs(_Ink i) {
  i.rrect(const Rect.fromLTWH(7, 31, 35, 38), 16);
  i.rrect(const Rect.fromLTWH(58, 31, 35, 38), 16);
  i.line(41, 50, 44.5, 50, halo: false);
  i.line(55.5, 50, 59, 50, halo: false);
  i.oval(50, 50, 7.5, 9, halo: false);
  i.dot(23, 31, 2.0);
  i.dot(77, 31, 2.0);
}

void _blindfold(_Ink i) {
  final mask = Path()
    ..moveTo(13, 42)
    ..cubicTo(17, 29, 33, 25, 50, 29)
    ..cubicTo(67, 25, 83, 29, 87, 42)
    ..cubicTo(90, 56, 80, 69, 64, 69)
    ..cubicTo(58, 69, 54, 65, 50, 60)
    ..cubicTo(46, 65, 42, 69, 36, 69)
    ..cubicTo(20, 69, 10, 56, 13, 42)
    ..close();
  i.outline(mask);
  final strapL = Path()
    ..moveTo(13, 43)
    ..cubicTo(7, 43, 5, 54, 11, 56);
  i.outline(strapL, fill: false, halo: false);
  final strapR = Path()
    ..moveTo(87, 43)
    ..cubicTo(93, 43, 95, 54, 89, 56);
  i.outline(strapR, fill: false, halo: false);
  final sheen = Path()
    ..moveTo(24, 40)
    ..cubicTo(31, 34, 41, 34, 47, 37);
  i.outline(sheen, fill: false, halo: false, width: 3.4);
  i.dot(50, 58, 2.0);
}

void _chastityBelt(_Ink i) {
  final band = Path()
    ..moveTo(11, 29)
    ..cubicTo(31, 18, 69, 18, 89, 29)
    ..lineTo(89, 40)
    ..cubicTo(69, 30, 31, 30, 11, 40)
    ..close();
  i.outline(band);
  final strapL = Path()
    ..moveTo(21, 37)
    ..cubicTo(23, 47, 29, 56, 39, 61);
  i.outline(strapL, fill: false);
  final strapR = Path()
    ..moveTo(79, 37)
    ..cubicTo(77, 47, 71, 56, 61, 61);
  i.outline(strapR, fill: false);
  final shield = Path()
    ..moveTo(39, 54)
    ..cubicTo(42, 50, 46, 50, 50, 53)
    ..cubicTo(54, 50, 58, 50, 61, 54)
    ..lineTo(64, 70)
    ..cubicTo(63, 82, 57, 88, 50, 90)
    ..cubicTo(43, 88, 37, 82, 36, 70)
    ..close();
  i.outline(shield);
  i.dot(50, 67, 3.8);
  i.line(50, 70, 50, 79, halo: false, width: 4.4);
}

// ---------- TOYS AND PLAY ----------

void _plug(_Ink i) {
  final gem = Path()
    ..moveTo(50, 8)
    ..lineTo(68, 21)
    ..lineTo(50, 33)
    ..lineTo(32, 21)
    ..close();
  i.outline(gem);
  i.line(32, 21, 68, 21, halo: false);
  i.line(50, 8, 50, 33, halo: false);
  i.line(44, 32, 43, 43, halo: false);
  i.line(56, 32, 57, 43, halo: false);
  final bulb = Path()
    ..moveTo(43, 43)
    ..lineTo(57, 43)
    ..cubicTo(70, 48, 73, 59, 68, 70)
    ..cubicTo(63, 79, 56, 86, 50, 90)
    ..cubicTo(44, 86, 37, 79, 32, 70)
    ..cubicTo(27, 59, 30, 48, 43, 43)
    ..close();
  i.outline(bulb);
  final sheen = Path()
    ..moveTo(40, 56)
    ..cubicTo(37, 62, 38, 70, 44, 77);
  i.outline(sheen, fill: false, halo: false, width: 3.4);
}

void _dildo(_Ink i) {
  final shaft = Path()
    ..moveTo(39, 74)
    ..cubicTo(38, 60, 36, 48, 38, 36)
    ..cubicTo(40, 26, 44, 16, 50, 14)
    ..cubicTo(56, 16, 60, 26, 62, 36)
    ..cubicTo(64, 48, 62, 60, 61, 74)
    ..close();
  i.outline(shaft);
  i.oval(50, 81, 25, 8);
  final ridge = Path()
    ..moveTo(38, 39)
    ..cubicTo(44, 44, 56, 44, 62, 39);
  i.outline(ridge, fill: false, halo: false, width: 3.8);
  i.line(45, 48, 45, 66, halo: false, width: 3.4);
}

void _vibrator(_Ink i) {
  final handle = Path()
    ..moveTo(43, 46)
    ..lineTo(42, 79)
    ..cubicTo(42, 86, 46, 91, 50, 91)
    ..cubicTo(54, 91, 58, 86, 58, 79)
    ..lineTo(57, 46);
  i.outline(handle, fill: false);
  i.circle(50, 30, 17);
  i.circle(50, 66, 4, halo: false);
  i.line(50, 74, 50, 81, halo: false, width: 3.4);
  for (final r in [27.0, 35.0]) {
    i.arc(50, 30, r, -0.55, 1.1, width: 3.6, halo: false);
    i.arc(50, 30, r, 3.14159 - 0.55, 1.1, width: 3.6, halo: false);
  }
}

void _gag(_Ink i) {
  final strap = Path()
    ..moveTo(10, 57)
    ..cubicTo(8, 57, 6, 55, 6, 52)
    ..cubicTo(6, 49, 8, 47, 10, 46)
    ..cubicTo(28, 36, 72, 36, 90, 46)
    ..cubicTo(92, 47, 94, 49, 94, 52)
    ..cubicTo(94, 55, 92, 57, 90, 57)
    ..cubicTo(72, 47, 28, 47, 10, 57)
    ..close();
  i.outline(strap);
  i.circle(50, 64.5, 15);
  final sheen = Path()
    ..moveTo(41, 62)
    ..cubicTo(41, 57, 45, 53, 50, 53);
  i.outline(sheen, fill: false, halo: false, width: 3.4);
  i.rrect(const Rect.fromLTWH(74, 44, 10, 11), 2.5, halo: false);
}

void _flogger(_Ink i) {
  i.circle(15, 90, 5, halo: false);
  i.line(22, 86, 42, 66, width: 8.6);
  i.line(35.5, 67.5, 40.5, 72.5, halo: false);
  final t1 = Path()
    ..moveTo(45, 63)
    ..cubicTo(51, 54, 59, 40, 69, 14);
  final t2 = Path()
    ..moveTo(46, 62)
    ..cubicTo(56, 52, 68, 38, 81, 20);
  final t3 = Path()
    ..moveTo(47, 61)
    ..cubicTo(60, 55, 75, 46, 89, 34);
  final t4 = Path()
    ..moveTo(47, 61)
    ..cubicTo(62, 58, 76, 55, 88, 49);
  i.outline(t1, fill: false, halo: false);
  i.outline(t2, fill: false, halo: false);
  i.outline(t3, fill: false, halo: false);
  i.outline(t4, fill: false, halo: false);
  i.dot(69, 14, 2.4);
  i.dot(81, 20, 2.4);
  i.dot(89, 34, 2.4);
  i.dot(88, 49, 2.4);
}

void _cage(_Ink i) {
  final ring = Path()
    ..moveTo(43, 17)
    ..cubicTo(43, 7, 57, 7, 57, 17);
  i.outline(ring, fill: false, halo: false);
  final dome = Path()
    ..moveTo(28, 78)
    ..lineTo(28, 44)
    ..cubicTo(28, 26, 37, 16, 50, 16)
    ..cubicTo(63, 16, 72, 26, 72, 44)
    ..lineTo(72, 78);
  i.outline(dome, fill: false);
  i.line(39, 30, 39, 75, halo: false);
  i.line(61, 30, 61, 75, halo: false);
  i.line(50, 18, 50, 50, halo: false, width: 3.8);
  i.rrect(const Rect.fromLTWH(21, 75, 58, 12), 5);
  final shackle = Path()
    ..moveTo(45, 60)
    ..lineTo(45, 55)
    ..cubicTo(45, 47, 55, 47, 55, 55)
    ..lineTo(55, 60);
  i.outline(shackle, fill: false, halo: false);
  i.rrect(const Rect.fromLTWH(41, 59, 18, 16), 4);
  i.dot(50, 67, 2.2);
}

// ---------- COSTUMES, DECOR AND LOCK ----------

void _maidCostume(_Ink i) {
  final dress = Path()
    ..moveTo(38, 24)
    ..cubicTo(34, 20, 26, 20, 22, 26)
    ..cubicTo(20, 32, 24, 38, 32, 38)
    ..lineTo(32, 50)
    ..lineTo(20, 82)
    ..cubicTo(18, 87, 22, 89, 27, 89)
    ..lineTo(73, 89)
    ..cubicTo(78, 89, 82, 87, 80, 82)
    ..lineTo(68, 50)
    ..lineTo(68, 38)
    ..cubicTo(76, 38, 80, 32, 78, 26)
    ..cubicTo(74, 20, 66, 20, 62, 24)
    ..cubicTo(58, 28, 54, 30, 50, 30)
    ..cubicTo(46, 30, 42, 28, 38, 24)
    ..close();
  i.outline(dress);
  final collar = Path()
    ..moveTo(43, 26)
    ..lineTo(50, 34)
    ..lineTo(57, 26);
  i.outline(collar, fill: false, halo: false, width: 3.6);
  i.line(32, 50, 68, 50, halo: false);
  final apron = Path()
    ..moveTo(38, 54)
    ..lineTo(62, 54)
    ..lineTo(67, 80)
    ..quadraticBezierTo(67, 85, 62, 85)
    ..lineTo(38, 85)
    ..quadraticBezierTo(33, 85, 33, 80)
    ..close();
  i.outline(apron);
  final bow = Path()
    ..moveTo(50, 56)
    ..cubicTo(46, 52, 42, 54, 44, 58)
    ..cubicTo(46, 60, 49, 58, 50, 56);
  i.outline(bow, fill: false, halo: false, width: 3.4);
  i.mirror(() => i.outline(bow, fill: false, halo: false, width: 3.4));
  i.dot(50, 56, 2.2);
}

void _bunny(_Ink i) {
  final earL = Path()
    ..moveTo(40, 37)
    ..cubicTo(34, 30, 33, 14, 39, 11)
    ..cubicTo(45, 9, 46, 24, 47, 34);
  i.outline(earL, fill: false);
  final earR = Path()
    ..moveTo(60, 37)
    ..cubicTo(66, 30, 67, 14, 61, 11)
    ..cubicTo(55, 9, 54, 24, 53, 34);
  i.outline(earR, fill: false);
  i.circle(50, 50, 17);
  i.dot(44, 48, 2.2);
  i.dot(56, 48, 2.2);
  final nose = Path()
    ..moveTo(47.5, 54)
    ..lineTo(52.5, 54)
    ..lineTo(50, 57.5)
    ..close();
  i.outline(nose, fill: true, halo: false, width: 2.4);
  final wingL = Path()
    ..moveTo(50, 71)
    ..lineTo(36, 63)
    ..lineTo(36, 79)
    ..close();
  i.outline(wingL);
  final wingR = Path()
    ..moveTo(50, 71)
    ..lineTo(64, 63)
    ..lineTo(64, 79)
    ..close();
  i.outline(wingR);
  i.circle(50, 71, 3.4, halo: false);
}

void _cat(_Ink i) {
  final head = Path()
    ..moveTo(28, 46)
    ..cubicTo(28, 41, 30, 37, 33, 34)
    ..lineTo(27, 15)
    ..cubicTo(26, 11, 30, 10, 33, 12)
    ..lineTo(47, 26)
    ..cubicTo(49, 25.5, 51, 25.5, 53, 26)
    ..lineTo(67, 12)
    ..cubicTo(70, 10, 74, 11, 73, 15)
    ..lineTo(67, 34)
    ..cubicTo(70, 37, 72, 41, 72, 46)
    ..cubicTo(79, 54, 79, 66, 71, 74)
    ..cubicTo(64, 80, 57, 83, 50, 83)
    ..cubicTo(43, 83, 36, 80, 29, 74)
    ..cubicTo(21, 66, 21, 54, 28, 46)
    ..close();
  i.outline(head);
  final eyeL = Path()
    ..moveTo(36, 52)
    ..quadraticBezierTo(41, 57, 46, 52);
  i.outline(eyeL, fill: false, halo: false, width: 3.8);
  final eyeR = Path()
    ..moveTo(54, 52)
    ..quadraticBezierTo(59, 57, 64, 52);
  i.outline(eyeR, fill: false, halo: false, width: 3.8);
  final nose = Path()
    ..moveTo(47.5, 60)
    ..lineTo(52.5, 60)
    ..lineTo(50, 63.5)
    ..close();
  i.outline(nose, fill: true, halo: false, width: 2.4);
  final mouthL = Path()
    ..moveTo(50, 63)
    ..quadraticBezierTo(48, 68, 44, 66);
  i.outline(mouthL, fill: false, halo: false, width: 3.2);
  final mouthR = Path()
    ..moveTo(50, 63)
    ..quadraticBezierTo(52, 68, 56, 66);
  i.outline(mouthR, fill: false, halo: false, width: 3.2);
  i.line(10, 56, 22, 57, halo: false, width: 3.2);
  i.line(10, 65, 22, 63, halo: false, width: 3.2);
  i.line(90, 56, 78, 57, halo: false, width: 3.2);
  i.line(90, 65, 78, 63, halo: false, width: 3.2);
}

void _mirror(_Ink i) {
  i.line(50, 66, 50, 82, width: 8.5);
  i.line(43, 73, 57, 73, halo: false);
  i.oval(50, 38, 25, 31, width: 4.8);
  i.oval(50, 38, 19, 25, width: 3.2, fill: false, halo: false);
  final shine = Path()
    ..moveTo(37, 40)
    ..cubicTo(37, 31, 41, 25, 47, 22);
  i.outline(shine, fill: false, halo: false, width: 3.4);
  i.line(79, 14, 79, 28, width: 3.4);
  i.line(72, 21, 86, 21, width: 3.4);
  i.dot(79, 21, 2.2);
}

void _candle(_Ink i) {
  final flame = Path()
    ..moveTo(50, 8)
    ..cubicTo(57, 17, 61, 24, 57, 31)
    ..cubicTo(54, 37, 46, 37, 43, 31)
    ..cubicTo(39, 24, 43, 17, 50, 8)
    ..close();
  i.outline(flame);
  final core = Path()
    ..moveTo(50, 19)
    ..cubicTo(54, 24, 55, 28, 52, 31.5)
    ..cubicTo(50, 33.5, 48, 32, 47.5, 29)
    ..cubicTo(47, 25, 48, 22, 50, 19)
    ..close();
  i.outline(core, fill: true, halo: false, width: 3.0);
  i.line(50, 35, 50, 41, halo: false, width: 3.8);
  final body = Path()
    ..moveTo(35, 40)
    ..lineTo(35, 85)
    ..cubicTo(35, 88, 37, 90, 40, 90)
    ..lineTo(60, 90)
    ..cubicTo(63, 90, 65, 88, 65, 85)
    ..lineTo(65, 40)
    ..close();
  i.outline(body);
  i.oval(50, 40, 15, 5.5, width: 4.2);
  final drip = Path()
    ..moveTo(42, 44)
    ..cubicTo(42, 50, 42, 55, 45, 57)
    ..cubicTo(48, 59, 50, 56, 50, 52)
    ..lineTo(50, 45);
  i.outline(drip, fill: false, halo: false, width: 3.6);
  i.line(39, 54, 39, 78, halo: false, width: 3.2);
}

void _lock(_Ink i) {
  final shackle = Path()
    ..moveTo(36, 46)
    ..lineTo(36, 35)
    ..cubicTo(36, 19, 64, 19, 64, 35)
    ..lineTo(64, 46);
  i.outline(shackle, fill: false);
  i.rrect(const Rect.fromLTWH(26, 44, 48, 44), 11);
  i.dot(50, 62, 5.2);
  i.line(50, 65, 50, 75, width: 5.6, halo: false);
}

void _fallback(_Ink i) {
  final spark = Path()
    ..moveTo(50, 12)
    ..cubicTo(53, 34, 66, 47, 88, 50)
    ..cubicTo(66, 53, 53, 66, 50, 88)
    ..cubicTo(47, 66, 34, 53, 12, 50)
    ..cubicTo(34, 47, 47, 34, 50, 12)
    ..close();
  i.outline(spark);
}
