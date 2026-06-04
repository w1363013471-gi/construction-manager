/// Stub for platforms that don't support localStorage (non-web).
class WebStorage {
  static void save(String key, String value) {}
  static String? load(String key) => null;
}
