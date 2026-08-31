import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_provider.dart';
import 'player_repository.dart';

// Provides a globally accessible instance of PlayerRepository
final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  final dbHelper = ref.read(databaseHelperProvider);
  return PlayerRepository(dbHelper);
});