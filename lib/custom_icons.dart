import 'package:flutter/material.dart';

/// Иконка в фирменном стиле Pulse: градиентный фиолетовый круг + силуэт.
/// size — диаметр круга (44 для карточек задач, 60 для гардероба).
Widget getIconForSubtype(String subtype, {double size = 60}) {
  switch (subtype) {
  // Игрушки
    case 'plug':
      return _styled(Icons.adjust, size);
    case 'tail_plug':
      return _styled(Icons.pets, size);
    case 'vibrating_plug':
      return _styled(Icons.vibration, size);
    case 'inflatable_plug':
      return _styled(Icons.open_in_full, size);
    case 'jewel_plug':
      return _styled(Icons.diamond, size);
    case 'kegel_balls':
      return _styled(Icons.blur_circular, size);
    case 'anal_douche':
      return _styled(Icons.shower, size);
    case 'dildo':
      return _styled(Icons.straighten, size);
    case 'prostate_massager':
      return _styled(Icons.explore, size);
    case 'vibrator':
      return _styled(Icons.vibration, size);
    case 'beads':
      return _styled(Icons.linear_scale, size);
    case 'chastity':
      return _styled(Icons.lock, size);
    case 'rope':
      return _styled(Icons.gesture, size);
    case 'gag':
      return _styled(Icons.sports_baseball, size);
    case 'masturbator':
      return _styled(Icons.opacity, size);
    case 'strapon':
      return _styled(Icons.arrow_upward, size);
    case 'paddle':
      return _styled(Icons.sports_tennis, size);
    case 'spreader_bar':
      return _styled(Icons.maximize, size);
    case 'pump':
      return _styled(Icons.air, size);
  // BDSM-аксессуары
    case 'nipple_clamps':
      return _styled(Icons.compress, size);
    case 'breast_forms':
      return _styled(Icons.bubble_chart, size);
    case 'collar':
      return _styled(Icons.trip_origin, size);
    case 'blindfold':
      return _styled(Icons.visibility_off, size);
    case 'cuffs':
      return _styled(Icons.link, size);
  // Костюмы
    case 'costume_maid':
      return _styled(Icons.cleaning_services, size);
    case 'costume_catgirl':
      return _styled(Icons.pets, size);
    case 'costume_nurse':
      return _styled(Icons.medical_services, size);
    case 'costume_student':
      return _styled(Icons.school, size);
    case 'costume_bunny':
      return _styled(Icons.cruelty_free, size);
    case 'costume_secretary':
      return _styled(Icons.work_outline, size);
  // Практики и уборка
    case 'water':
      return _styled(Icons.water_drop, size);
    case 'posture':
      return _styled(Icons.accessibility_new, size);
    case 'voice':
      return _styled(Icons.record_voice_over, size);
    case 'skincare':
      return _styled(Icons.spa, size);
    case 'clean_home':
      return _styled(Icons.cleaning_services, size);
  // Одежда: низ
    case 'skirt':
      return _painted(const _SkirtPainter(), size);
    case 'tutu':
      return _painted(const _SkirtPainter(), size);
    case 'pants':
      return _painted(
          const _PantsPainter(hemY: 0.85, outerHalf: 0.18, innerGap: 0.04),
          size);
    case 'jeans':
      return _painted(
          const _PantsPainter(hemY: 0.90, outerHalf: 0.16, innerGap: 0.03),
          size);
    case 'capri':
      return _painted(
          const _PantsPainter(hemY: 0.68, outerHalf: 0.17, innerGap: 0.04),
          size);
    case 'shorts':
      return _painted(
          const _PantsPainter(hemY: 0.60, outerHalf: 0.18, innerGap: 0.05),
          size);
    case 'leggings':
      return _painted(
          const _PantsPainter(hemY: 0.88, outerHalf: 0.10, innerGap: 0.02),
          size);
    case 'dress':
      return _painted(const _DressPainter(), size);
    case 'sarafan':
      return _painted(const _DressPainter(), size);
    case 'jumpsuit':
      return _styled(Icons.checkroom, size);
    case 'stockings':
      return _painted(const _HosieryPainter(joined: false), size);
    case 'tights':
      return _painted(const _HosieryPainter(joined: true), size);
    case 'kneesocks':
      return _painted(const _HosieryPainter(joined: false), size);
    case 'lingerie':
    case 'panties_thong':
    case 'panties_tanga':
    case 'panties_brazilian':
    case 'panties_shorts':
    case 'bra_bralette':
    case 'bra_pushup':
    case 'bra_balconette':
    case 'bra_sport':
    case 'lingerie_set':
      return _painted(const _LingeriePainter(), size);
    case 'garter_belt':
      return _styled(Icons.swap_horiz, size);
  // Одежда: верх
    case 'blouse':
    case 'sweater':
    case 'turtleneck':
    case 'oversized_shirt':
    case 'tunic':
      return _painted(const _TopPainter(sleeves: true), size);
    case 'top':
    case 'bodysuit':
      return _painted(const _TopPainter(sleeves: false), size);
  // Верхняя одежда
    case 'jacket':
    case 'coat':
    case 'cardigan':
    case 'trench':
    case 'puffer':
    case 'fur_coat':
      return _painted(const _OuterPainter(), size);
  // Обувь
    case 'heels':
      return _painted(const _ShoePainter(heel: true), size);
    case 'sandals':
    case 'ballerinas':
      return _painted(const _ShoePainter(heel: false), size);
    case 'boots':
    case 'booties':
      return _painted(const _BootPainter(low: false), size);
    case 'sneakers':
      return _painted(const _BootPainter(low: true), size);
    case 'home_shoes':
    case 'slippers':
      return _painted(const _SlipperPainter(), size);
  // Дом и сон
    case 'nightgown':
      return _painted(const _DressPainter(), size);
    case 'pajamas':
      return _styled(Icons.bedtime, size);
    case 'robe':
      return _styled(Icons.dry_cleaning, size);
    case 'swimsuit':
      return _styled(Icons.pool, size);
  // Аксессуары
    case 'glasses':
      return _styled(Icons.remove_red_eye, size);
    case 'bag':
      return _styled(Icons.backpack, size);
    case 'jewelry':
      return _styled(Icons.diamond, size);
    case 'hat':
      return _painted(const _HatPainter(), size);
    case 'scarf':
      return _styled(Icons.waves, size);
    case 'gloves':
      return _styled(Icons.pan_tool, size);
    case 'makeup':
      return _styled(Icons.face_retouching_natural, size);
    default:
      return _styled(Icons.category, size);
  }
}

Widget _styled(IconData icon, double size) {
  return _IconShell(
    size: size,
    child: Icon(icon,
        color: const Color(0xFFC77DFF),
        size: (size * 0.47).roundToDouble()),
  );
}

Widget _painted(CustomPainter painter, double size) {
  return _IconShell(
    size: size,
    child: CustomPaint(
        size: Size(size * 0.57, size * 0.57), painter: painter),
  );
}

class _IconShell extends StatelessWidget {
  final Widget child;
  final double size;
  const _IconShell({required this.child, required this.size});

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

// ---------- СИЛУЭТЫ ОДЕЖДЫ И ОБУВИ ----------

class _SkirtPainter extends CustomPainter {
  const _SkirtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.36, h * 0.24)
      ..lineTo(w * 0.64, h * 0.24)
      ..lineTo(w * 0.88, h * 0.82)
      ..lineTo(w * 0.12, h * 0.82)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(
        Offset(w * 0.32, h * 0.18), Offset(w * 0.68, h * 0.18), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DressPainter extends CustomPainter {
  const _DressPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.40, h * 0.14)
      ..lineTo(w * 0.60, h * 0.14)
      ..lineTo(w * 0.60, h * 0.34)
      ..lineTo(w * 0.90, h * 0.86)
      ..lineTo(w * 0.10, h * 0.86)
      ..lineTo(w * 0.40, h * 0.34)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PantsPainter extends CustomPainter {
  final double hemY;
  final double outerHalf;
  final double innerGap;
  const _PantsPainter(
      {required this.hemY, required this.outerHalf, required this.innerGap});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * (0.5 - outerHalf), h * 0.16)
      ..lineTo(w * (0.5 + outerHalf), h * 0.16)
      ..lineTo(w * (0.5 + outerHalf), h * hemY)
      ..lineTo(w * (0.5 + innerGap), h * hemY)
      ..lineTo(w * 0.5, h * (hemY - 0.30 < 0.20 ? 0.20 : hemY - 0.30))
      ..lineTo(w * (0.5 - innerGap), h * hemY)
      ..lineTo(w * (0.5 - outerHalf), h * hemY)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HosieryPainter extends CustomPainter {
  final bool joined;
  const _HosieryPainter({required this.joined});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    if (joined) {
      final path = Path()
        ..moveTo(w * 0.36, h * 0.12)
        ..lineTo(w * 0.64, h * 0.12)
        ..lineTo(w * 0.64, h * 0.32)
        ..lineTo(w * 0.60, h * 0.88)
        ..lineTo(w * 0.52, h * 0.88)
        ..lineTo(w * 0.50, h * 0.36)
        ..lineTo(w * 0.48, h * 0.88)
        ..lineTo(w * 0.40, h * 0.88)
        ..lineTo(w * 0.36, h * 0.32)
        ..close();
      canvas.drawPath(path, paint);
    } else {
      for (final cx in [0.32, 0.68]) {
        final path = Path()
          ..moveTo(w * (cx - 0.07), h * 0.18)
          ..lineTo(w * (cx + 0.07), h * 0.18)
          ..lineTo(w * (cx + 0.06), h * 0.86)
          ..lineTo(w * (cx - 0.06), h * 0.86)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawLine(
          Offset(w * (cx - 0.09), h * 0.13),
          Offset(w * (cx + 0.09), h * 0.13),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LingeriePainter extends CustomPainter {
  const _LingeriePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    final left = Path()
      ..moveTo(w * 0.28, h * 0.32)
      ..lineTo(w * 0.50, h * 0.32)
      ..lineTo(w * 0.50, h * 0.62)
      ..close();
    final right = Path()
      ..moveTo(w * 0.50, h * 0.32)
      ..lineTo(w * 0.72, h * 0.32)
      ..lineTo(w * 0.50, h * 0.62)
      ..close();
    canvas.drawPath(left, paint);
    canvas.drawPath(right, paint);
    canvas.drawLine(
        Offset(w * 0.30, h * 0.32), Offset(w * 0.34, h * 0.14), paint);
    canvas.drawLine(
        Offset(w * 0.70, h * 0.32), Offset(w * 0.66, h * 0.14), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopPainter extends CustomPainter {
  final bool sleeves;
  const _TopPainter({required this.sleeves});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    if (sleeves) {
      final path = Path()
        ..moveTo(w * 0.38, h * 0.18)
        ..lineTo(w * 0.62, h * 0.18)
        ..lineTo(w * 0.82, h * 0.34)
        ..lineTo(w * 0.74, h * 0.48)
        ..lineTo(w * 0.64, h * 0.38)
        ..lineTo(w * 0.64, h * 0.86)
        ..lineTo(w * 0.36, h * 0.86)
        ..lineTo(w * 0.36, h * 0.38)
        ..lineTo(w * 0.26, h * 0.48)
        ..lineTo(w * 0.18, h * 0.34)
        ..close();
      canvas.drawPath(path, paint);
    } else {
      final path = Path()
        ..moveTo(w * 0.36, h * 0.28)
        ..lineTo(w * 0.64, h * 0.28)
        ..lineTo(w * 0.72, h * 0.84)
        ..lineTo(w * 0.28, h * 0.84)
        ..close();
      canvas.drawPath(path, paint);
      canvas.drawLine(
          Offset(w * 0.40, h * 0.28), Offset(w * 0.42, h * 0.12), paint);
      canvas.drawLine(
          Offset(w * 0.60, h * 0.28), Offset(w * 0.58, h * 0.12), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OuterPainter extends CustomPainter {
  const _OuterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.38, h * 0.16)
      ..lineTo(w * 0.62, h * 0.16)
      ..lineTo(w * 0.84, h * 0.32)
      ..lineTo(w * 0.76, h * 0.46)
      ..lineTo(w * 0.64, h * 0.36)
      ..lineTo(w * 0.64, h * 0.90)
      ..lineTo(w * 0.36, h * 0.90)
      ..lineTo(w * 0.36, h * 0.36)
      ..lineTo(w * 0.24, h * 0.46)
      ..lineTo(w * 0.16, h * 0.32)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(
        Offset(w * 0.50, h * 0.16), Offset(w * 0.42, h * 0.30), paint);
    canvas.drawLine(
        Offset(w * 0.50, h * 0.16), Offset(w * 0.58, h * 0.30), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShoePainter extends CustomPainter {
  final bool heel;
  const _ShoePainter({required this.heel});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.12, h * 0.62)
      ..quadraticBezierTo(w * 0.30, h * 0.48, w * 0.52, h * 0.52)
      ..lineTo(w * 0.88, h * 0.60)
      ..lineTo(w * 0.88, h * 0.72)
      ..lineTo(w * 0.12, h * 0.72)
      ..close();
    canvas.drawPath(path, paint);
    if (heel) {
      final heelPath = Path()
        ..moveTo(w * 0.16, h * 0.72)
        ..lineTo(w * 0.22, h * 0.92)
        ..lineTo(w * 0.30, h * 0.92)
        ..lineTo(w * 0.26, h * 0.72)
        ..close();
      canvas.drawPath(heelPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BootPainter extends CustomPainter {
  final bool low;
  const _BootPainter({required this.low});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    final topY = low ? 0.30 : 0.12;
    final path = Path()
      ..moveTo(w * 0.36, h * topY)
      ..lineTo(w * 0.64, h * topY)
      ..lineTo(w * 0.64, h * 0.55)
      ..lineTo(w * 0.88, h * 0.55)
      ..lineTo(w * 0.88, h * 0.78)
      ..lineTo(w * 0.30, h * 0.78)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SlipperPainter extends CustomPainter {
  const _SlipperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.62),
          width: w * 0.7,
          height: h * 0.3),
      paint,
    );
    final strap = Path()
      ..moveTo(w * 0.30, h * 0.55)
      ..quadraticBezierTo(w * 0.5, h * 0.28, w * 0.70, h * 0.55);
    canvas.drawPath(strap, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HatPainter extends CustomPainter {
  const _HatPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _stroke();
    final w = size.width, h = size.height;
    canvas.drawLine(
        Offset(w * 0.10, h * 0.64), Offset(w * 0.90, h * 0.64), paint);
    final dome = Path()
      ..moveTo(w * 0.26, h * 0.64)
      ..quadraticBezierTo(w * 0.30, h * 0.16, w * 0.50, h * 0.16)
      ..quadraticBezierTo(w * 0.70, h * 0.16, w * 0.74, h * 0.64);
    canvas.drawPath(dome, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Paint _stroke() {
  return Paint()
    ..color = const Color(0xFFC77DFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
}