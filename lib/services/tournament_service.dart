import 'dart:math';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/match.dart';
import '../models/player.dart';

class TournamentService {
  final DatabaseHelper db;
  TournamentService(this.db);

  Future<List<MatchResult>> runRandomRound(int tournamentId) async {
    final rows = await db.tournamentPlayers(tournamentId);
    final players = rows.map(Player.fromMap).toList()..shuffle(Random());
    if (players.length < 2) throw Exception('Add at least 2 players before starting a round.');

    final roundRows = await db.matchesForTournament(tournamentId);
    final round = roundRows.isEmpty ? 1 : (roundRows.map((r) => r['round'] as int).reduce(max) + 1);
    final matches = <MatchResult>[];
    final random = Random();
    for (var i = 0; i + 1 < players.length; i += 2) {
      final p1 = players[i];
      final p2 = players[i + 1];
      final winner = random.nextBool() ? p1 : p2;
      final result = MatchResult(
        tournamentId: tournamentId,
        player1Id: p1.id!,
        player2Id: p2.id!,
        winnerId: winner.id!,
        round: round,
        playedAt: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      );
      await db.insert('matches', result.toMap()..remove('id'));
      matches.add(result);
    }
    if (players.length.isOdd) {
      // The unmatched player gets a bye and no match is stored.
    }
    return matches;
  }
}
