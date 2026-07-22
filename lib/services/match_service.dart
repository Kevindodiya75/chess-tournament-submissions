import '../models/match.dart';
import '../models/player.dart';
import '../repositories/match_repository.dart';
import '../core/utils/random_match_generator.dart';

class MatchService {
  final MatchRepository _repository = MatchRepository();

  Future<List<MatchModel>> generateMatches({
    required int tournamentId,
    required List<Player> players,
    int round = 1,
  }) async {
    final pairs = RandomMatchGenerator.generate(players);

    List<MatchModel> generatedMatches = [];

    for (final pair in pairs) {
      final winner = RandomMatchGenerator.chooseWinner(
        pair[0],
        pair[1],
      );

      final match = MatchModel(
        tournamentId: tournamentId,
        playerOneId: pair[0].id!,
        playerTwoId: pair[1].id!,
        winnerId: winner.id!,
        round: round,
      );

      await _repository.saveMatch(match);

      generatedMatches.add(match);
    }

    return generatedMatches;
  }

  Future<List<MatchModel>> getTournamentMatches(
    int tournamentId,
  ) async {
    return await _repository.getTournamentMatches(
      tournamentId,
    );
  }

  Future<void> clearAllMatches() async {
    await _repository.deleteAllMatches();
  }
}