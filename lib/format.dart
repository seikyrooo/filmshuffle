/// 136 -> "2 jam 16 menit"
String duration(int minutes) => [
  if (minutes >= 60) '${minutes ~/ 60} jam',
  if (minutes % 60 > 0) '${minutes % 60} menit',
].join(' ');

/// 8.268 -> "8,3"
String rating(double value) => value.toStringAsFixed(1).replaceFirst('.', ',');

/// 29563 -> "29.563"
String thousands(int value) => '$value'.replaceAllMapped(
  RegExp(r'\d(?=(\d{3})+$)'),
  (match) => '${match[0]}.',
);
