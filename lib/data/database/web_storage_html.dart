import 'dart:html' show window;

/// Uses browser localStorage for persistence.
class WebStorage {
  static void save(String key, String value) {
    window.localStorage[key] = value;
  }

  static String? load(String key) {
    return window.localStorage[key];
  }
}
