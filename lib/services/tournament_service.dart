import '../models/tournament.dart';
import '../models/tournament_player.dart';
import '../repositories/tournament_repository.dart';

class TournamentService {
  final TournamentRepository _repository = TournamentRepository();

  Future<List<Tournament>> getAllTournaments() async {
    return await _repository.getTournaments();
  }

  Future<void> createTournament(Tournament tournament) async {
    await _repository.addTournament(tournament);
  }

  Future<void> updateTournament(Tournament tournament) async {
    await _repository.updateTournament(tournament);
  }

  Future<void> deleteTournament(int id) async {
    await _repository.deleteTournament(id);
  }

  Future<void> assignPlayers(
    int tournamentId,
    List<int> playerIds,
  ) async {
    for (final id in playerIds) {
      await _repository.addPlayerToTournament(
        TournamentPlayer(
          tournamentId: tournamentId,
          playerId: id,
        ),
      );
    }
  }

  Future<List<int>> getTournamentPlayers(
    int tournamentId,
  ) async {
    return await _repository.getPlayerIds(tournamentId);
  }
}