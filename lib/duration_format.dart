import 'app_locale.dart';

String formatDurationRu(Duration d, {bool compact = false}) {
  if (d.isNegative) d = Duration.zero;
  final totalSec = d.inSeconds;
  if (totalSec == 0) return AppLocale.instance.tf('{n}с', {'n': '0'});

  final years = totalSec ~/ (365 * 24 * 3600);
  int rem = totalSec % (365 * 24 * 3600);
  final months = rem ~/ (30 * 24 * 3600);
  rem %= (30 * 24 * 3600);
  final days = rem ~/ (24 * 3600);
  rem %= (24 * 3600);
  final hours = rem ~/ 3600;
  rem %= 3600;
  final minutes = rem ~/ 60;
  final seconds = rem % 60;

  String u(int n, String key) =>
      AppLocale.instance.tf(key, {'n': '$n'});

  if (compact) {
    if (years > 0) {
      return months > 0
          ? '${u(years, '{n}г')} ${u(months, '{n}м')}'
          : '${u(years, '{n}г')} ${u(days, '{n}д')}';
    }
    if (months > 0) {
      return days > 0
          ? '${u(months, '{n}м')} ${u(days, '{n}д')}'
          : u(months, '{n}м');
    }
    if (days > 0) {
      return hours > 0
          ? '${u(days, '{n}д')} ${u(hours, '{n}ч')}'
          : u(days, '{n}д');
    }
    if (hours > 0) {
      return minutes > 0
          ? '${u(hours, '{n}ч')} ${u(minutes, '{n}м')}'
          : u(hours, '{n}ч');
    }
    if (minutes > 0) {
      return seconds > 0
          ? '${u(minutes, '{n}м')} ${u(seconds, '{n}с')}'
          : u(minutes, '{n}м');
    }
    return u(seconds, '{n}с');
  }

  final parts = <String>[];
  if (years > 0) parts.add(u(years, '{n}г'));
  if (months > 0) parts.add(u(months, '{n}м'));
  if (days > 0) parts.add(u(days, '{n}д'));
  if (hours > 0) parts.add(u(hours, '{n}ч'));
  if (minutes > 0) parts.add(u(minutes, '{n}мин'));
  if (seconds > 0) parts.add(u(seconds, '{n}с'));
  if (parts.isEmpty) return AppLocale.instance.tf('{n}с', {'n': '0'});
  return parts.join(' ');
}
