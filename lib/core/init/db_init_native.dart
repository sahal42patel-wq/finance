import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void initializeDatabase() {
  debugPrint('DB_INIT: Checking platform...');
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    debugPrint('DB_INIT: Desktop detected. Initializing FFI...');
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    debugPrint('DB_INIT: FFI initialized and factory set.');
  } else {
    debugPrint('DB_INIT: Not desktop (Android/iOS/Web). Skipping FFI.');
  }
}
