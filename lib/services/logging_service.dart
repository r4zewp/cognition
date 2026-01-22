
import 'package:flutter/foundation.dart';

class LoggingService extends ChangeNotifier {
  final List<String> _logLines = [];
  final int _maxLines = 20;

  List<String> get logLines => _logLines;

  void log(String message) {
    final timestamp = DateTime.now().toIso8601String();
    final logMessage = '$timestamp: $message';
    if (kDebugMode) {
      print(logMessage);
    }
    _logLines.add(logMessage);
    if (_logLines.length > _maxLines) {
      _logLines.removeRange(0, _logLines.length - _maxLines);
    }
    notifyListeners();
  }
}
