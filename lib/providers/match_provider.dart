import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/match.dart';
import '../repositories/match_repository.dart';

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepository();
});

final matchProvider =
    StateNotifierProvider<MatchNotifier, List<ChessMatch>>((ref) {
  return MatchNotifier(
    ref.read(matchRepositoryProvider),
  );
});

class MatchNotifier extends StateNotifier<List<ChessMatch>> {
  final MatchRepository repository;

  MatchNotifier(this.repository) : super([]);

  Future<void> loadMatches(int tournamentId) async {
    state = await repository.getMatchesByTournament(tournamentId);
  }

  Future<void> addMatch(ChessMatch match) async {
    await repository.insertMatch(match);
    await loadMatches(match.tournamentId);
  }

  Future<void> updateWinner(
    int tournamentId,
    int matchId,
    String winner,
  ) async {
    await repository.updateWinner(matchId, winner);
    await loadMatches(tournamentId);
  }

  Future<void> clearMatches(int tournamentId) async {
    await repository.deleteTournamentMatches(tournamentId);
    await loadMatches(tournamentId);
  }
}