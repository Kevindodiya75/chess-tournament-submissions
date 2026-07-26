import '../models/dashboard_stats.dart';
import 'player_repository.dart';
import 'tournament_repository.dart';
import 'match_repository.dart';

class DashboardRepository {
  final PlayerRepository _playerRepository = PlayerRepository();
  final TournamentRepository _tournamentRepository = TournamentRepository();
  final MatchRepository _matchRepository = MatchRepository();

  Future<DashboardStats> getDashboardStats() async {
    final totalPlayers = await _playerRepository.getPlayerCount();

    final totalTournaments = await _tournamentRepository.getTournamentCount();

    final totalMatches = await _matchRepository.getMatchCount();

    final completedMatches = await _matchRepository.getCompletedMatchCount();

    final pendingMatches = await _matchRepository.getPendingMatchCount();

    return DashboardStats(
      totalPlayers: totalPlayers,
      totalTournaments: totalTournaments,
      totalMatches: totalMatches,
      completedMatches: completedMatches,
      pendingMatches: pendingMatches,
    );
  }
}
