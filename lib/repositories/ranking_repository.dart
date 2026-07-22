import '../core/utils/ranking_calculator.dart';
import '../models/player.dart';
import '../models/ranking.dart';
import 'match_repository.dart';
import 'player_repository.dart';

class RankingRepository {
  final PlayerRepository _playerRepository = PlayerRepository();
  final MatchRepository _matchRepository = MatchRepository();

  Future<List<Ranking>> getRankings() async {
    final List<Player> players = await _playerRepository.getPlayers();
    final matches = await _matchRepository.getMatches();

    final rankedPlayers =
        RankingCalculator.calculateRanking(players, matches);

    final Map<int, int> wins = {};

    for (final match in matches) {
      wins[match.winnerId] = (wins[match.winnerId] ?? 0) + 1;
    }

    List<Ranking> rankings = [];

    for (int i = 0; i < rankedPlayers.length; i++) {
      final player = rankedPlayers[i];

      final winCount = wins[player.id] ?? 0;

      rankings.add(
        Ranking(
          player: player,
          wins: winCount,
          losses: matches.length - winCount,
          rank: i + 1,
        ),
      );
    }

    return rankings;
  }
}