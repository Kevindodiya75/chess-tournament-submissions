import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database_helper.dart';
import '../models/player.dart';
import '../models/tournament.dart';
import '../models/tournament_player.dart';

final tournamentProvider =
    StateNotifierProvider<TournamentNotifier, List<Tournament>>(
  (ref) => TournamentNotifier(),
);

class TournamentNotifier extends StateNotifier<List<Tournament>> {
  TournamentNotifier() : super([]) {
    loadTournaments();
  }

  final db = DatabaseHelper.instance;

  Future<void> loadTournaments() async {
    state = await db.getTournaments();
  }

  Future<void> addTournament(Tournament tournament) async {
    await db.insertTournament(tournament);
    await loadTournaments();
  }

  Future<void> updateTournament(Tournament tournament) async {
    await db.updateTournament(tournament);
    await loadTournaments();
  }

  Future<void> deleteTournament(int id) async {
    await db.deleteTournament(id);
    await loadTournaments();
  }

  Future<void> addPlayer(
      int tournamentId,
      int playerId,
      ) async {
    await db.addPlayerToTournament(
      TournamentPlayer(
        tournamentId: tournamentId,
        playerId: playerId,
      ),
    );
  }

  Future<void> removePlayer(
      int tournamentId,
      int playerId,
      ) async {
    await db.removePlayerFromTournament(
      tournamentId,
      playerId,
    );
  }

  Future<List<Player>> getPlayers(int tournamentId) async {
    return db.getPlayersOfTournament(tournamentId);
  }
}