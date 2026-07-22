import '../models/ranking.dart';
import '../repositories/ranking_repository.dart';

class RankingService {
  final RankingRepository _repository =
      RankingRepository();

  Future<List<Ranking>> getRankings() async {
    return await _repository.getRankings();
  }

  Future<List<Ranking>> getTopThreePlayers() async {
    final rankings = await _repository.getRankings();

    rankings.sort(
      (a, b) => b.wins.compareTo(a.wins),
    );

    if (rankings.length <= 3) {
      return rankings;
    }

    return rankings.take(3).toList();
  }
}