import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_provider.dart';
import 'tournament_repository.dart';

final tournamentRepositoryProvider = Provider<TournamentRepository>((ref) {
  final dbHelper = ref.read(databaseHelperProvider);
  return TournamentRepository(dbHelper);
});