import '../../../models/tournament.dart';
import '../../../services/tournament_service.dart';

class TournamentController {
  final TournamentService _service = TournamentService();

  Future<List<Tournament>> getTournaments() async {
    return await _service.getAllTournaments();
  }

  Future<void> createTournament(
    Tournament tournament,
  ) async {
    await _service.createTournament(tournament);
  }

  Future<void> updateTournament(
    Tournament tournament,
  ) async {
    await _service.updateTournament(tournament);
  }

  Future<void> deleteTournament(
    int tournamentId,
  ) async {
    await _service.deleteTournament(tournamentId);
  }

  Future<void> assignPlayers({
    required int tournamentId,
    required List<int> playerIds,
  }) async {
    await _service.assignPlayers(
      tournamentId,
      playerIds,
    );
  }

  Future<List<int>> getAssignedPlayers(
    int tournamentId,
  ) async {
    return await _service.getTournamentPlayers(
      tournamentId,
    );
  }
}