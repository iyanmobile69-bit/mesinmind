// Helper tanggal tanpa package tambahan (format Indonesia sederhana).
const List<String> kMonthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> kDayShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

/// Buang bagian jam -> tanggal saja.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime today() => dateOnly(DateTime.now());

/// Kunci hari untuk penyimpanan aktivitas: yyyy-mm-dd.
String dayKey(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

/// Selisih hari (b - a) berdasarkan tanggal saja.
int daysBetween(DateTime a, DateTime b) =>
    dateOnly(b).difference(dateOnly(a)).inDays;

/// Format "12 Maret 2026".
String formatLongDate(DateTime d) => '${d.day} ${kMonthNames[d.month - 1]} ${d.year}';

/// Format "12 Mar".
String formatShortDate(DateTime d) =>
    '${d.day} ${kMonthNames[d.month - 1].substring(0, 3)}';

/// Teks jarak hari: "hari ini", "besok", "3 hari lagi", "2 hari lalu".
String dueLabel(DateTime due) {
  final diff = daysBetween(today(), due);
  if (diff <= 0) return diff == 0 ? 'hari ini' : 'terlambat';
  if (diff == 1) return 'besok';
  return '$diff hari lagi';
}

/// Jam dua digit "07:05".
String formatClock(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
