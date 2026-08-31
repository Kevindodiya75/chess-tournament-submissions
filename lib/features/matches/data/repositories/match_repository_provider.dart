import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_provider.dart';
import 'match_repository.dart';

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  final dbHelper = ref.read(databaseHelperProvider);
  return MatchRepository(dbHelper);
});