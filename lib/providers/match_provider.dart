import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/match.dart';
import '../repositories/match_repository.dart';

final matchRepositoryProvider =
    Provider<MatchRepository>((ref) {
  return MatchRepository();
});

final matchProvider =
    StateNotifierProvider<MatchNotifier, AsyncValue<List<MatchModel>>>(
  (ref) {
    return MatchNotifier(
      ref.read(matchRepositoryProvider),
    );
  },
);

class MatchNotifier
    extends StateNotifier<AsyncValue<List<MatchModel>>> {
  final MatchRepository repository;

  MatchNotifier(this.repository)
      : super(const AsyncLoading()) {
    loadMatches();
  }

  Future<void> loadMatches() async {
    state = const AsyncLoading();

    try {
      final matches = await repository.getMatches();
      state = AsyncData(matches);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> saveMatch(MatchModel match) async {
    await repository.saveMatch(match);
    await loadMatches();
  }

  Future<void> clearMatches() async {
    await repository.deleteAllMatches();
    await loadMatches();
  }
}