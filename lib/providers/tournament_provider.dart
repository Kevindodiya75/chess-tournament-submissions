import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../models/tournament_player.dart';
import '../repositories/tournament_repository.dart';

final tournamentRepositoryProvider =
    Provider<TournamentRepository>((ref) {
  return TournamentRepository();
});

final tournamentProvider = StateNotifierProvider<
    TournamentNotifier,
    AsyncValue<List<Tournament>>>(
  (ref) {
    return TournamentNotifier(
      ref.read(tournamentRepositoryProvider),
    );
  },
);

class TournamentNotifier
    extends StateNotifier<AsyncValue<List<Tournament>>> {
  final TournamentRepository repository;

  TournamentNotifier(this.repository)
      : super(const AsyncLoading()) {
    loadTournaments();
  }

  Future<void> loadTournaments() async {
    state = const AsyncLoading();

    try {
      final tournaments = await repository.getTournaments();
      state = AsyncData(tournaments);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> addTournament(Tournament tournament) async {
    await repository.addTournament(tournament);
    await loadTournaments();
  }

  Future<void> updateTournament(Tournament tournament) async {
    await repository.updateTournament(tournament);
    await loadTournaments();
  }

  Future<void> deleteTournament(int id) async {
    await repository.deleteTournament(id);
    await loadTournaments();
  }

  Future<void> addPlayerToTournament(
    TournamentPlayer player,
  ) async {
    await repository.addPlayerToTournament(player);
  }
}