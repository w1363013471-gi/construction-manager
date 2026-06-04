class AppDateUtils {
  AppDateUtils._();

  static String now() {
    return DateTime.now().toIso8601String();
  }

  static String today() {
    final d = DateTime.now();
    return DateTime(d.year, d.month, d.day).toIso8601String();
  }

  static String format(String isoString) {
    if (isoString.isEmpty) return '';
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return isoString;
    return '${dt.year}-${_pad(dt.month)}-${_pad(dt.day)}';
  }

  static String formatShort(String isoString) {
    if (isoString.isEmpty) return '';
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return isoString;
    return '${_pad(dt.month)}-${_pad(dt.day)}';
  }

  static String formatMonth(String isoString) {
    if (isoString.isEmpty) return '';
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return isoString;
    return '${dt.year}年${dt.month}月';
  }

  static DateTime? parse(String isoString) {
    return DateTime.tryParse(isoString);
  }

  static String monthKey(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return '';
    return '${dt.year}-${_pad(dt.month)}';
  }

  static String weekKey(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return '';
    // Monday as start of week
    final monday = dt.subtract(Duration(days: dt.weekday - 1));
    return '${monday.year}-${_pad(monday.month)}-${_pad(monday.day)}';
  }

  static bool isToday(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return false;
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  static bool isThisWeek(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return false;
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    return dt.isAfter(monday.subtract(const Duration(days: 1))) &&
        dt.isBefore(sunday.add(const Duration(days: 1)));
  }

  static bool isThisMonth(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return false;
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month;
  }

  static String _pad(int n) => n.toString().padLeft(2, '0');
}
