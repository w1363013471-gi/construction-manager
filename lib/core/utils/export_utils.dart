/// Placeholder for Excel export functionality.
/// Will be implemented with the `excel` package.
import '../constants/app_enums.dart';

class ExportUtils {
  ExportUtils._();

  /// Maps trades to Chinese labels for export
  static String tradeLabel(String trade) {
    try {
      return Trade.values.firstWhere((t) => t.name == trade).label;
    } catch (_) {
      return trade;
    }
  }

  /// Maps project status to Chinese labels for export
  static String statusLabel(String status) {
    try {
      return ProjectStatus.values.firstWhere((s) => s.name == status).label;
    } catch (_) {
      return status;
    }
  }
}
