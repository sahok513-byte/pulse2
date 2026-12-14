String formatDurationRu(Duration d, {bool compact = false}) {
  if (d.isNegative) d = Duration.zero;
  final totalSec = d.inSeconds;
  if (totalSec == 0) return '0с';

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

  if (compact) {
    if (years > 0) return months > 0 ? '$yearsг $monthsм' : '$yearsг $daysд';
    if (months > 0) return days > 0 ? '$yearsг $monthsм' : '$yearsг $daysд';
    if (days > 0) return hours > 0 ? '$daysд $hoursч' : '$daysд';
    if (hours > 0) return minutes > 0 ? '$hoursч $minutesм' : '$hoursч';
    if (minutes > 0) return seconds > 0 ? '$minutesм $secondsс' : '$minutesм';
    return '$secondsс';
  }

  final parts = <String>[];
  if (years > 0) parts.add('$yearsг');
  if (months > 0) parts.add('$monthsм');
  if (days > 0) parts.add('$daysд');
  if (hours > 0) parts.add('$hoursч');
  if (minutes > 0) parts.add('$minutesмин');
  if (seconds > 0) parts.add('$secondsс');
  if (parts.isEmpty) return '0с';
  return parts.join(' ');
}