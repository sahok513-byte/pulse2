
void _today(_Ink i) {
  final body = Path()
    ..moveTo(29, 21)
    ..lineTo(71, 21)
    ..quadraticBezierTo(84, 21, 84, 34)
    ..lineTo(84, 74)
    ..quadraticBezierTo(84, 87, 71, 87)
    ..lineTo(29, 87)
    ..quadraticBezierTo(16, 87, 16, 74)
    ..lineTo(16, 34)
    ..quadraticBezierTo(16, 21, 29, 21)
    ..close();
  i.outline(body);
  i.detail(Path()
    ..moveTo(17, 39)
    ..lineTo(83, 39));
  i.rrect(const Rect.fromLTWH(30, 10, 9, 20), 4.5);
  i.mirror(() => i.rrect(const Rect.fromLTWH(30, 10, 9, 20), 4.5));
  i.circle(50, 63, 12, halo: false);
  i.sparkle(50, 63, 6.2);
  i.dot(28, 54, 2.2);
  i.dot(72, 54, 2.2);
}

void _diary(_Ink i) {
  final page = Path()
    ..moveTo(50, 26)
    ..cubicTo(40, 19, 25, 18, 13, 23)
    ..lineTo(13, 78)
    ..cubicTo(25, 73, 40, 74, 50, 80)
    ..close();
  i.outline(page);
  i.mirror(() => i.outline(page));
  i.line(50, 26, 50, 80, halo: false);
  final line1 = Path()
    ..moveTo(22, 38)
    ..quadraticBezierTo(31, 35, 41, 42);
  i.detail(line1);
  i.mirror(() => i.detail(line1));
  final line2 = Path()
    ..moveTo(22, 56)
    ..quadraticBezierTo(31, 53, 41, 60);
  i.detail(line2);
  i.mirror(() => i.detail(line2));
  final ribbon = Path()
    ..moveTo(63, 11)
    ..lineTo(79, 11)
    ..lineTo(79, 33)
    ..lineTo(71, 27)
    ..lineTo(63, 33)
    ..close();
  i.outline(ribbon, width: 4.0, halo: false);
}

void _wardrobe(_Ink i) {
  i.circle(50, 17, 5.5, halo: false);
  final hanger = Path()
    ..moveTo(50, 23)
    ..lineTo(50, 31)
    ..lineTo(18, 50)
    ..quadraticBezierTo(13, 55, 20, 58)
    ..lineTo(80, 58)
    ..quadraticBezierTo(87, 55, 82, 50)
    ..lineTo(50, 31);
  i.outline(hanger, fill: false);
  final dress = Path()
    ..moveTo(39, 58)
    ..lineTo(38, 47)
    ..cubicTo(38, 43, 34, 41, 34, 37)
    ..lineTo(40, 33)
    ..quadraticBezierTo(50, 41, 60, 33)
    ..lineTo(66, 37)
    ..cubicTo(66, 41, 62, 43, 62, 47)
    ..lineTo(61, 58)
    ..lineTo(76, 83)
    ..quadraticBezierTo(80, 90, 72, 90)
    ..lineTo(28, 90)
    ..quadraticBezierTo(20, 90, 24, 83)
    ..close();
  i.outline(dress);
  final waist = Path()
    ..moveTo(39, 64)
    ..quadraticBezierTo(50, 68, 61, 64);
  i.detail(waist);
  i.detail(Path()
    ..moveTo(50, 68)
    ..lineTo(50, 87));
}

void _rewards(_Ink i) {
  final box = Path()
    ..moveTo(26, 40)
    ..lineTo(74, 40)
    ..quadraticBezierTo(82, 40, 82, 48)
    ..lineTo(82, 78)
    ..quadraticBezierTo(82, 87, 73, 87)
    ..lineTo(27, 87)
    ..quadraticBezierTo(18, 87, 18, 78)
    ..lineTo(18, 48)
    ..quadraticBezierTo(18, 40, 26, 40)
    ..close();
  i.outline(box);
  i.rrect(const Rect.fromLTWH(12, 28, 76, 16), 7);
  i.line(50, 28, 50, 87, halo: false);
  final bowLeft = Path()
    ..moveTo(50, 28)
    ..cubicTo(40, 28, 29, 23, 30, 15)
    ..cubicTo(31, 8, 43, 10, 50, 28);
  i.outline(bowLeft);
  final bowRight = Path()
    ..moveTo(50, 28)
    ..cubicTo(60, 28, 71, 23, 70, 15)
    ..cubicTo(69, 8, 57, 10, 50, 28);
  i.outline(bowRight);
  final laceLeft = Path()
    ..moveTo(28, 57)
    ..lineTo(35, 63)
    ..lineTo(42, 57);
  i.detail(laceLeft);
  i.mirror(() => i.detail(laceLeft));
  i.dot(23, 72, 2.2);
  i.dot(77, 72, 2.2);
}

void _settings(_Ink i) {
  final gear = Path();
  for (var k = 0; k < 8; k++) {
    final center = math.pi * 2 * k / 8;
    final points = [
      for (final p in [
        [center - 0.3, 30.0],
        [center - 0.15, 41.0],
        [center + 0.15, 41.0],
        [center + 0.3, 30.0],
      ])
        Offset(
          50 + math.cos(p[0]) * p[1],
          50 + math.sin(p[0]) * p[1],
        ),
    ];
    if (k == 0) {
      gear.moveTo(points.first.dx, points.first.dy);
    } else {
      gear.lineTo(points.first.dx, points.first.dy);
    }
    for (final p in points.skip(1)) {
      gear.lineTo(p.dx, p.dy);
    }
  }
  gear.close();
  i.outline(gear);
  i.circle(50, 50, 10.5, halo: false);
  i.circle(50, 50, 4.0, halo: false);
  i.dot(50, 50, 2.2);
}

void _fallback(_Ink i) {
  i.sparkle(50, 50, 34);
}
