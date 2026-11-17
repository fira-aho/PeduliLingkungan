/// Kelas bantuan untuk format tanggal bahasa Indonesia yang aman tanpa error locale intl.
abstract final class DateHelper {
  static const List<String> _bulanLengkap = [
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

  static const List<String> _bulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Format tanggal lengkap bahasa Indonesia: "14 November 2026"
  static String formatLengkap(DateTime tanggal) {
    if (tanggal.month < 1 || tanggal.month > 12) {
      return '${tanggal.day}-${tanggal.month}-${tanggal.year}';
    }
    return '${tanggal.day} ${_bulanLengkap[tanggal.month - 1]} ${tanggal.year}';
  }

  /// Format tanggal singkat bahasa Indonesia: "14 Nov 2026"
  static String formatSingkat(DateTime tanggal) {
    if (tanggal.month < 1 || tanggal.month > 12) {
      return '${tanggal.day}-${tanggal.month}-${tanggal.year}';
    }
    return '${tanggal.day} ${_bulanSingkat[tanggal.month - 1]} ${tanggal.year}';
  }
}

