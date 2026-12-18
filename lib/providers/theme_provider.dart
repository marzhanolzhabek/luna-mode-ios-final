import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService storage;
  ThemeProvider(this.storage) : _dark = storage.dark;
  bool _dark;
  bool get dark => _dark;
  Future<void> setDark(bool value) async {
    final previous = _dark;
    _dark = value; notifyListeners();
    try { await storage.saveDark(value); }
    catch (_) { _dark = previous; notifyListeners(); rethrow; }
  }
}
