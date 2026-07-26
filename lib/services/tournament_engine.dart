import 'dart:math';

import '../database/database_helper.dart';
import '../models/match.dart';
import '../models/player.dart';

class TournamentEngine {
  TournamentEngine._();

  static final DatabaseHelper _db = DatabaseHelper.instance;
  static final Random _random = Random();

  /// Generate first round
  static Future<List<Match>> generateRoundOne(int tournamentId) async {
    await _db.deleteMatches(tournamentId);

    final players = await _db.getPlayersForTournament(tournamentId);

    if (players.length < 2) {
      throw Exception("Minimum 2 players required");
    }

    players.shuffle(_random);

    final List<Match> matches = [];

    String matchType;

    if (players.length == 2) {
      matchType = "Final";
    } else if (players.length == 4) {
      matchType = "Semi Final";
    } else {
      matchType = "Quarter Final";
    }

    for (int i = 0; i < players.length; i += 2) {
      if (i + 1 >= players.length) break;

      final match = Match(
        tournamentId: tournamentId,
        round: 1,
        matchType: matchType,
        player1Id: players[i].id!,
        player2Id: players[i + 1].id!,
      );

      final id = await _db.insertMatch(match);

      matches.add(match.copyWith(id: id));
    }

    return matches;
  }

  /// Generate random winners
  static Future<void> generateRandomWinners(int tournamentId) async {
    final matches = await _db.getMatches(tournamentId);

    for (final match in matches) {
      if (match.winnerId != null) continue;

      final winner = _random.nextBool() ? match.player1Id : match.player2Id;

      await _db.updateWinner(match.id!, winner);
    }

    final lastRound = await getLastRound(tournamentId);

    final completed = await isRoundCompleted(tournamentId, lastRound);

    if (!completed) return;

    final winners = await getRoundWinners(tournamentId, lastRound);

    if (winners.length > 1) {
      await generateNextRound(tournamentId, lastRound);
    }
  }

  /// Winners of one round
  static Future<List<int>> getRoundWinners(int tournamentId, int round) async {
    final matches = await _db.getMatches(tournamentId);

    return matches
        .where((m) => m.round == round && m.winnerId != null)
        .map((m) => m.winnerId!)
        .toList();
  }

  /// Generate the next knockout round
  static Future<void> generateNextRound(
    int tournamentId,
    int currentRound,
  ) async {
    final winners = await getRoundWinners(tournamentId, currentRound);

    if (winners.length < 2) {
      return;
    }

    final nextRound = currentRound + 1;

    String matchType;

    if (winners.length == 2) {
      matchType = "Final";
    } else {
      matchType = "Semi Final";
    }

    final matches = await _db.getMatches(tournamentId);

    final alreadyExists = matches.any((m) => m.round == nextRound);

    if (alreadyExists) {
      return;
    }

    for (int i = 0; i < winners.length; i += 2) {
      if (i + 1 >= winners.length) break;

      await _db.insertMatch(
        Match(
          tournamentId: tournamentId,
          round: nextRound,
          matchType: matchType,
          player1Id: winners[i],
          player2Id: winners[i + 1],
        ),
      );
    }
  }

  /// Returns true if every match in a round has a winner
  static Future<bool> isRoundCompleted(int tournamentId, int round) async {
    final matches = await _db.getMatches(tournamentId);

    final roundMatches = matches.where((m) => m.round == round).toList();

    if (roundMatches.isEmpty) {
      return false;
    }

    return roundMatches.every((m) => m.winnerId != null);
  }

  /// Returns the latest round number
  static Future<int> getLastRound(int tournamentId) async {
    final matches = await _db.getMatches(tournamentId);

    if (matches.isEmpty) {
      return 0;
    }

    int maxRound = 1;

    for (final match in matches) {
      if (match.round > maxRound) {
        maxRound = match.round;
      }
    }

    return maxRound;
  }
}
