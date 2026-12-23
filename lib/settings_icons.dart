import 'dart:math' as math;
import 'package:flutter/material.dart';

const Color kSettingsIconColor = Color(0xFFC77DFF);

Widget getSettingsIcon(String key, {double size = 44}) {
  return _SettingsIconShell(
    size: size,
    child: CustomPaint(
      size: Size(size * 0.56, size * 0.56),
      painter: _painterFor(key),
    ),
  );
}

CustomPainter _painterFor(String key) {
  switch (key) {
    case 'privacy':
      return const _PrivacyPainter();
    case 'schedule':
      return const _SchedulePainter();
    case 'tasks':
      return const _TasksPainter();
    case 'hypno':
      return const _HypnoPainter();
    case 'belt':
      return const _BeltPainter();
    case 'notifications':
      return const _BellPainter();
    case 'language':
      return const _LanguagePainter();
    case 'stats':
      return const _StatsPainter();
    case 'app_icon':
      return const _AppIconPainter();
    case 'pin':
      return const _PinPainter();
    case 'work':
      return const _WorkPainter();
    case 'sleep':
      return const _SleepPainter();
    case 'music':
      return const _MusicPainter();
    case 'voice':
      return const _VoicePainter();
    case 'hypno_words':
      return const _HypnoWordsPainter();
    default:
      return const _SettingsPainter();
  }
}

Paint _iconStroke() => Paint()
  ..color = kSettingsIconColor
  ..style = PaintingStyle.stroke
  ..strokeWidth = 2.4
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _SettingsIconShell extends StatelessWidget {
  final double size;
  final Widget child;

  const _SettingsIconShell({required this.size, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF9D4EDD).withValues(alpha: 0.45),
              const Color(0xFF16161A),
            ],
          ),
          border: Border.all(
            color: const Color(0xFF9D4EDD).withValues(alpha: 0.4),
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _PrivacyPainter extends CustomPainter {
  const _PrivacyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final eye = Path()
      ..moveTo(w * 0.08, h * 0.52)
      ..quadraticBezierTo(w * 0.5, h * 0.12, w * 0.92, h * 0.52)
      ..quadraticBezierTo(w * 0.5, h * 0.92, w * 0.08, h * 0.52);
    canvas.drawPath(eye, p);
    canvas.drawCircle(Offset(w * 0.5, h * 0.52), w * 0.14, p);
    canvas.drawLine(Offset(w * 0.16, h * 0.84), Offset(w * 0.84, h * 0.16), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SchedulePainter extends CustomPainter {
  const _SchedulePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.22, w * 0.72, h * 0.64),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(rect, p);
    canvas.drawLine(Offset(w * 0.14, h * 0.42), Offset(w * 0.86, h * 0.42), p);
    canvas.drawLine(Offset(w * 0.34, h * 0.12), Offset(w * 0.34, h * 0.28), p);
    canvas.drawLine(Offset(w * 0.66, h * 0.12), Offset(w * 0.66, h * 0.28), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TasksPainter extends CustomPainter {
  const _TasksPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    for (final y in [0.28, 0.52, 0.76]) {
      canvas.drawCircle(Offset(w * 0.18, h * y), w * 0.04, p);
      canvas.drawLine(Offset(w * 0.34, h * y), Offset(w * 0.88, h * y), p);
    }
    final check = Path()
      ..moveTo(w * 0.12, h * 0.24)
      ..lineTo(w * 0.18, h * 0.32)
      ..lineTo(w * 0.28, h * 0.18);
    canvas.drawPath(check, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HypnoPainter extends CustomPainter {
  const _HypnoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final path = Path();
    for (double t = 0; t < 4 * math.pi; t += 0.12) {
      final r = (size.width * 0.42) * (t / (4 * math.pi));
      final x = c.dx + r * math.cos(t);
      final y = c.dy + r * math.sin(t);
      if (t == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BeltPainter extends CustomPainter {
  const _BeltPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final lock = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.32, h * 0.44, w * 0.36, h * 0.38),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(lock, p);
    final shackle = Path()
      ..moveTo(w * 0.40, h * 0.44)
      ..lineTo(w * 0.40, h * 0.28)
      ..quadraticBezierTo(w * 0.50, h * 0.10, w * 0.60, h * 0.28)
      ..lineTo(w * 0.60, h * 0.44);
    canvas.drawPath(shackle, p);
    canvas.drawCircle(Offset(w * 0.50, h * 0.62), w * 0.05, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BellPainter extends CustomPainter {
  const _BellPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final bell = Path()
      ..moveTo(w * 0.24, h * 0.66)
      ..quadraticBezierTo(w * 0.28, h * 0.24, w * 0.50, h * 0.14)
      ..quadraticBezierTo(w * 0.72, h * 0.24, w * 0.76, h * 0.66)
      ..close();
    canvas.drawPath(bell, p);
    canvas.drawLine(Offset(w * 0.16, h * 0.66), Offset(w * 0.84, h * 0.66), p);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.78), width: w * 0.18, height: h * 0.12),
      0,
      math.pi,
      false,
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LanguagePainter extends CustomPainter {
  const _LanguagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.38, p);
    canvas.drawLine(Offset(w * 0.12, h * 0.5), Offset(w * 0.88, h * 0.5), p);
    final oval = Rect.fromCenter(center: Offset(w * 0.5, h * 0.5), width: w * 0.36, height: h * 0.76);
    canvas.drawOval(oval, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StatsPainter extends CustomPainter {
  const _StatsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    canvas.drawLine(Offset(w * 0.14, h * 0.84), Offset(w * 0.86, h * 0.84), p);
    canvas.drawLine(Offset(w * 0.14, h * 0.84), Offset(w * 0.14, h * 0.20), p);
    final bars = [0.58, 0.40, 0.66, 0.30];
    for (int i = 0; i < bars.length; i++) {
      final x = w * (0.24 + i * 0.16);
      canvas.drawLine(Offset(x, h * 0.84), Offset(x, h * bars[i]), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AppIconPainter extends CustomPainter {
  const _AppIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.20, w * 0.60, h * 0.60),
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(r, p);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.12, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PinPainter extends CustomPainter {
  const _PinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.26, h * 0.44, w * 0.48, h * 0.40),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(r, p);
    final shackle = Path()
      ..moveTo(w * 0.36, h * 0.44)
      ..lineTo(w * 0.36, h * 0.28)
      ..quadraticBezierTo(w * 0.50, h * 0.08, w * 0.64, h * 0.28)
      ..lineTo(w * 0.64, h * 0.44);
    canvas.drawPath(shackle, p);
    canvas.drawCircle(Offset(w * 0.5, h * 0.62), w * 0.05, p);
    canvas.drawLine(Offset(w * 0.5, h * 0.66), Offset(w * 0.5, h * 0.76), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WorkPainter extends CustomPainter {
  const _WorkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.36, w * 0.76, h * 0.48),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(r, p);
    final handle = Path()
      ..moveTo(w * 0.34, h * 0.36)
      ..lineTo(w * 0.34, h * 0.24)
      ..quadraticBezierTo(w * 0.50, h * 0.12, w * 0.66, h * 0.24)
      ..lineTo(w * 0.66, h * 0.36);
    canvas.drawPath(handle, p);
    canvas.drawLine(Offset(w * 0.12, h * 0.58), Offset(w * 0.88, h * 0.58), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SleepPainter extends CustomPainter {
  const _SleepPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final crescent = Path()
      ..moveTo(w * 0.62, h * 0.18)
      ..quadraticBezierTo(w * 0.24, h * 0.32, w * 0.40, h * 0.68)
      ..quadraticBezierTo(w * 0.54, h * 0.90, w * 0.84, h * 0.74)
      ..quadraticBezierTo(w * 0.50, h * 0.74, w * 0.62, h * 0.18);
    canvas.drawPath(crescent, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MusicPainter extends CustomPainter {
  const _MusicPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * 0.32, h * 0.70), w * 0.10, p);
    canvas.drawLine(Offset(w * 0.42, h * 0.70), Offset(w * 0.42, h * 0.22), p);
    canvas.drawLine(Offset(w * 0.42, h * 0.22), Offset(w * 0.74, h * 0.30), p);
    canvas.drawLine(Offset(w * 0.74, h * 0.30), Offset(w * 0.74, h * 0.62), p);
    canvas.drawCircle(Offset(w * 0.64, h * 0.62), w * 0.10, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _VoicePainter extends CustomPainter {
  const _VoicePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.28, h * 0.5);
    for (int i = 0; i < 3; i++) {
      final r = w * (0.14 + i * 0.16);
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -0.7,
        1.4,
        false,
        p,
      );
    }
    canvas.drawCircle(c, w * 0.05, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HypnoWordsPainter extends CustomPainter {
  const _HypnoWordsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final w = size.width;
    final h = size.height;
    final cloud = Path()
      ..moveTo(w * 0.20, h * 0.66)
      ..quadraticBezierTo(w * 0.08, h * 0.40, w * 0.32, h * 0.34)
      ..quadraticBezierTo(w * 0.44, h * 0.14, w * 0.66, h * 0.28)
      ..quadraticBezierTo(w * 0.90, h * 0.32, w * 0.80, h * 0.66)
      ..close();
    canvas.drawPath(cloud, p);
    canvas.drawLine(Offset(w * 0.34, h * 0.50), Offset(w * 0.66, h * 0.50), p);
    canvas.drawLine(Offset(w * 0.40, h * 0.58), Offset(w * 0.60, h * 0.58), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SettingsPainter extends CustomPainter {
  const _SettingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = _iconStroke();
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final path = Path();
    const teeth = 8;
    for (int i = 0; i <= teeth * 2; i++) {
      final angle = (math.pi * 2 * i) / (teeth * 2);
      final r = i.isEven ? size.width * 0.40 : size.width * 0.30;
      final x = c.dx + r * math.cos(angle);
      final y = c.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, p);
    canvas.drawCircle(c, size.width * 0.14, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}