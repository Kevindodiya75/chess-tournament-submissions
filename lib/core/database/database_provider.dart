import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_helper.dart';

// Provides a globally accessible instance of DatabaseHelper
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});