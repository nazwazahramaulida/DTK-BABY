const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String formatDay(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String formatDate(DateTime d) => '${formatDay(d)} ${d.year}';

String formatHour(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}.${minute.toString().padLeft(2, '0')}';

String formatTime(DateTime d) => formatHour(d.hour, d.minute);

/// 10.4 -> "10,4"
String formatMgDl(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

/// "10,4" atau "10.4" -> 10.4
double? parseDecimal(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

String formatAge(int hours) =>
    hours < 72 ? '$hours jam' : '${hours ~/ 24} hari';
