import 'dart:math';
import 'package:flutter/material.dart';

Widget getSettingsIcon(String key, {double size = 44}) {
  switch (key) {
    case 'pin':
      return _painted(const _PinPainter(), size);
    case 'privacy':
      return _painted(const _PrivacyPainter(), size);
    case 'schedule':
      return _painted(const _SchedulePainter(), size);
    case 'tasks':
      return _painted(const _TasksPainter(), size);
    case 'hypno':
      return _painted(const _HypnoPainter(), size);
    case 'belt':
      return _painted(const _BeltPainter(), size);
    case 'notifications':
      return _painted(const _NotificationsPainter(), size);
    case 'language':
      return _painted(const _LanguagePainter(), size);
    case 'stats':
      return _painted(const _StatsPainter(), size);
    case 'music':
      return _painted(const _MusicPainter(), size);
    case 'voice':
      return _painted(const _VoicePainter(), size);
    case 'hypno_words':
      return _painted(const _HypnoWordsPainter(), size);
    case 'work':
      return _painted(const _WorkPainter(), size);
    case 'sleep':
      return _painted(const _SleepPainter(), size);
    case 'app_icon':
      return _painted(const _AppIconPainter(), size);
    case 'settings':
      return _painted(const _SettingsPainter(), size);
    case 'safety':
      return _painted(const _SafetyPainter(), size);
    default:
      return _painted(const _SettingsPainter(), size);
  }
}

class _SettingsShell extends StatelessWidget {
  final Widget child;
  final double size;
  const _SettingsShell({required this.child, required this.size});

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
          border:
              Border.all(color: const Color(0xFF9D4EDD).withValues(alpha: 0.4)),
        ),
        child: Center(child: child),
      ),
    );
  }
}

Widget _painted(CustomPainter painter, double size) {
  return _SettingsShell(
    size: size,
    child: CustomPaint(
        size: Size(size * 0.57, size * 0.57), painter: painter),
  );
}

Paint _stroke() => Paint()
  ..color = const Color(0xFFC77DFF)
  ..style = PaintingStyle.stroke
  ..strokeWidth = 2.2
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _fill() => Paint()
  ..color = const Color(0xFFC77DFF)
  ..style = PaintingStyle.fill;

class _PinPainter extends CustomPainter {
  const _PinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.1, w * 0.8, h * 0.8),
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(rr, s);
    for (final dx in [0.32, 0.68]) {
      for (final dy in [0.32, 0.68]) {
        canvas.drawCircle(Offset(w * dx, h * dy), w * 0.09, f);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PrivacyPainter extends CustomPainter {
  const _PrivacyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    final eye = Path()
      ..moveTo(w * 0.1, h * 0.5)
      ..quadraticBezierTo(w * 0.5, h * 0.15, w * 0.9, h * 0.5)
      ..quadraticBezierTo(w * 0.5, h * 0.85, w * 0.1, h * 0.5);
    canvas.drawPath(eye, s);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.09, f);
    canvas.drawLine(
        Offset(w * 0.15, h * 0.85), Offset(w * 0.85, h * 0.15), s);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SchedulePainter extends CustomPainter {
  const _SchedulePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.2, w * 0.8, h * 0.75),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(rr, s);
    canvas.drawLine(Offset(w * 0.1, h * 0.38), Offset(w * 0.9, h * 0.38), s);
    canvas.drawLine(Offset(w * 0.3, h * 0.1), Offset(w * 0.3, h * 0.28), s);
    canvas.drawLine(Offset(w * 0.7, h * 0.1), Offset(w * 0.7, h * 0.28), s);
    for (final dx in [0.3, 0.5, 0.7]) {
      for (final dy in [0.55, 0.75]) {
        canvas.drawCircle(Offset(w * dx, h * dy), w * 0.04, f);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TasksPainter extends CustomPainter {
  const _TasksPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    for (int i = 0; i < 3; i++) {
      final y = h * (0.25 + i * 0.25);
      final ck = Path()
        ..moveTo(w * 0.1, y)
        ..lineTo(w * 0.18, y + h * 0.06)
        ..lineTo(w * 0.28, y - h * 0.08);
      canvas.drawPath(ck, s);
      canvas.drawLine(Offset(w * 0.35, y), Offset(w * 0.9, y), s);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HypnoPainter extends CustomPainter {
  const _HypnoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    final cx = w * 0.5, cy = h * 0.5;
    final path = Path();
    const turns = 2.5;
    const steps = 60;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final theta = t * turns * 2 * pi;
      final r = w * 0.42 * t;
      final x = cx + r * cos(theta);
      final y = cy + r * sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, s);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BeltPainter extends CustomPainter {
  const _BeltPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.2, h * 0.42, w * 0.6, h * 0.48),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(rr, s);
    final arc = Path()
      ..moveTo(w * 0.3, h * 0.42)
      ..arcToPoint(
        Offset(w * 0.7, h * 0.42),
        radius: Radius.circular(w * 0.2),
        clockwise: false,
      );
    canvas.drawPath(arc, s);
    canvas.drawCircle(Offset(w * 0.5, h * 0.62), w * 0.06, f);
    canvas.drawLine(Offset(w * 0.5, h * 0.65), Offset(w * 0.5, h * 0.78), s);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NotificationsPainter extends CustomPainter {
  const _NotificationsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    final bell = Path()
      ..moveTo(w * 0.15, h * 0.75)
      ..lineTo(w * 0.15, h * 0.5)
      ..quadraticBezierTo(w * 0.15, h * 0.2, w * 0.5, h * 0.2)
      ..quadraticBezierTo(w * 0.85, h * 0.2, w * 0.85, h * 0.5)
      ..lineTo(w * 0.85, h * 0.75)
      ..lineTo(w * 0.9, h * 0.8)
      ..lineTo(w * 0.1, h * 0.8)
      ..close();
    canvas.drawPath(bell, s);
    canvas.drawCircle(Offset(w * 0.5, h * 0.88), w * 0.06, f);
    canvas.drawCircle(Offset(w * 0.5, h * 0.14), w * 0.04, f);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LanguagePainter extends CustomPainter {
  const _LanguagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.4, s);
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.5), width: w * 0.4, height: h * 0.8),
      s,
    );
    canvas.drawLine(Offset(w * 0.1, h * 0.5), Offset(w * 0.9, h * 0.5), s);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StatsPainter extends CustomPainter {
  const _StatsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    canvas.drawLine(Offset(w * 0.1, h * 0.85), Offset(w * 0.9, h * 0.85), s);
    canvas.drawRect(Rect.fromLTWH(w * 0.18, h * 0.55, w * 0.16, h * 0.3), f);
    canvas.drawRect(Rect.fromLTWH(w * 0.42, h * 0.3, w * 0.16, h * 0.55), f);
    canvas.drawRect(Rect.fromLTWH(w * 0.66, h * 0.45, w * 0.16, h * 0.4), f);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MusicPainter extends CustomPainter {
  const _MusicPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.3, h * 0.72), width: w * 0.28, height: h * 0.2),
      f,
    );
    canvas.drawLine(Offset(w * 0.44, h * 0.7), Offset(w * 0.44, h * 0.2), s);
    final flag = Path()
      ..moveTo(w * 0.44, h * 0.2)
      ..quadraticBezierTo(w * 0.72, h * 0.25, w * 0.72, h * 0.48);
    canvas.drawPath(flag, s);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _VoicePainter extends CustomPainter {
  const _VoicePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    final heights = [0.3, 0.6, 0.4, 0.7, 0.35];
    for (int i = 0; i < heights.length; i++) {
      final x = w * (0.15 + i * 0.18);
      final barH = h * heights[i];
      final yTop = (h - barH) / 2;
      canvas.drawLine(Offset(x, yTop), Offset(x, yTop + barH), s);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HypnoWordsPainter extends CustomPainter {
  const _HypnoWordsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final f = _fill();
    final w = size.width, h = size.height;
    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.15, w * 0.8, h * 0.6),
      Radius.circular(w * 0.1),
    );
    canvas.drawRRect(rr, s);
    final tail = Path()
      ..moveTo(w * 0.3, h * 0.75)
      ..lineTo(w * 0.25, h * 0.9)
      ..lineTo(w * 0.4, h * 0.75);
    canvas.drawPath(tail, s);
    for (final dx in [0.3, 0.5, 0.7]) {
      canvas.drawCircle(Offset(w * dx, h * 0.45), w * 0.05, f);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WorkPainter extends CustomPainter {
  const _WorkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.35, w * 0.8, h * 0.55),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(rr, s);
    final handle = Path()
      ..moveTo(w * 0.3, h * 0.35)
      ..arcToPoint(
        Offset(w * 0.7, h * 0.35),
        radius: Radius.circular(w * 0.15),
        clockwise: false,
      );
    canvas.drawPath(handle, s);
    canvas.drawLine(Offset(w * 0.1, h * 0.55), Offset(w * 0.9, h * 0.55), s);
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.55), width: w * 0.1, height: h * 0.15),
      s,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SleepPainter extends CustomPainter {
  const _SleepPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final f = _fill();
    final w = size.width, h = size.height;
    final moonCircle = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(w * 0.55, h * 0.55), radius: w * 0.38));
    final cutCircle = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(w * 0.78, h * 0.35), radius: w * 0.32));
    final moon = Path.combine(PathOperation.difference, moonCircle, cutCircle);
    canvas.drawPath(moon, f);
    canvas.drawCircle(Offset(w * 0.15, h * 0.22), w * 0.03, f);
    canvas.drawCircle(Offset(w * 0.28, h * 0.12), w * 0.02, f);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AppIconPainter extends CustomPainter {
  const _AppIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    for (final dx in [0.15, 0.55]) {
      for (final dy in [0.15, 0.55]) {
        final rr = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * dx, h * dy, w * 0.3, h * 0.3),
          Radius.circular(w * 0.06),
        );
        canvas.drawRRect(rr, s);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SettingsPainter extends CustomPainter {
  const _SettingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    final cx = w * 0.5, cy = h * 0.5;
    const teeth = 8;
    final path = Path();
    for (int i = 0; i < teeth * 2; i++) {
      final angle = i * pi / teeth;
      final r = i.isEven ? w * 0.45 : w * 0.28;
      final x = cx + r * cos(angle);
      final y = cy + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, s);
    canvas.drawCircle(Offset(cx, cy), w * 0.12, s);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SafetyPainter extends CustomPainter {
  const _SafetyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = _stroke();
    final w = size.width, h = size.height;
    final shield = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..lineTo(w * 0.85, h * 0.25)
      ..lineTo(w * 0.85, h * 0.6)
      ..quadraticBezierTo(w * 0.85, h * 0.85, w * 0.5, h * 0.95)
      ..quadraticBezierTo(w * 0.15, h * 0.85, w * 0.15, h * 0.6)
      ..lineTo(w * 0.15, h * 0.25)
      ..close();
    canvas.drawPath(shield, s);
    final check = Path()
      ..moveTo(w * 0.35, h * 0.55)
      ..lineTo(w * 0.47, h * 0.68)
      ..lineTo(w * 0.68, h * 0.4);
    canvas.drawPath(check, s);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}