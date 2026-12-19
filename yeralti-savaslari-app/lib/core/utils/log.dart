import 'package:flutter/foundation.dart';

/// Hata yutulan yerlerde sessiz kalmamak için: yalnızca debug derlemede yazar.
void logError(String where, Object error) {
  if (kDebugMode) debugPrint('[$where] $error');
}
