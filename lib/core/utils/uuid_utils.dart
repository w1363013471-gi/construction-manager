/// Simple UUID v4 generator.
class UuidUtils {
  UuidUtils._();

  static String generate() {
    // Generate a 32-char hex string from timestamp + random
    final now = DateTime.now().microsecondsSinceEpoch;
    final timeHex = now.toRadixString(16).padLeft(16, '0');
    final random = _randomHex(16);
    final combined = '$timeHex$random';
    return '${combined.substring(0, 8)}-'
        '${combined.substring(8, 12)}-'
        '${combined.substring(12, 16)}-'
        '${combined.substring(16, 20)}-'
        '${combined.substring(20, 32)}';
  }

  static String _randomHex(int length) {
    const chars = '0123456789abcdef';
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      buffer.write(chars[DateTime.now().microsecond % chars.length]);
    }
    return buffer.toString();
  }
}
