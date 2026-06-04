import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../data/database/database_helper.dart';
import '../../data/database/web_db.dart';

/// Provides the singleton DatabaseHelper instance
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

/// Provides the Database instance.
/// On web, uses a localStorage-backed in-memory database since sqflite FFI is unavailable.
/// On native, the database is initialized asynchronously via [databaseFutureProvider].
final databaseProvider = Provider<Database>((ref) {
  if (kIsWeb) {
    return WebDb();
  }
  throw UnsupportedError(
    'Use databaseFutureProvider for async database initialization on native.',
  );
});

/// Async database provider for native platforms.
final databaseFutureProvider = FutureProvider<Database>((ref) async {
  if (kIsWeb) {
    return WebDb();
  }
  final helper = ref.watch(databaseHelperProvider);
  return helper.database;
});
