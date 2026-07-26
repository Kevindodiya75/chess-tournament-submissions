import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../repositories/tournament_repository.dart';

final tournamentRepositoryProvider = Provider<TournamentRepository>((ref) {
  return TournamentRepository();
});

final tournamentProvider =
    StateNotifierProvider<TournamentNotifier, List<Tournament>>((ref) {
  return TournamentNotifier(
    ref.read(tournamentRepositoryProvider),
  );
});

class TournamentNotifier extends StateNotifier<List<Tournament>> {
  final TournamentRepository repository;

  TournamentNotifier(this.repository) : super([]) {
    loadTournaments();
  }

  Future<void> loadTournaments() async {
    state = await repository.getTournaments();
  }

  Future<void> addTournament(Tournament tournament) async {
    await repository.insertTournament(tournament);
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
}