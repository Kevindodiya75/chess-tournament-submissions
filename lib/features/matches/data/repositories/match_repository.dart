import 'dart:math';
import '../../../../core/database/database_helper.dart';
import '../../../players/data/models/player_model.dart';
import '../models/match_model.dart';

class MatchRepository {
  final DatabaseHelper _dbHelper;

  MatchRepository(this._dbHelper);

  // 1. Generate Random Pairings for Enrolled Players
  Future<void> generateRandomMatches(int tournamentId) async {
    final db = await _dbHelper.database;

    // Fetch all players assigned to this tournament
    final List<Map<String, dynamic>> playerRows = await db.rawQuery('''
      SELECT player_id FROM tournament_players WHERE tournament_id = ?
    ''', [tournamentId]);

    List<int> playerIds = playerRows.map((row) => row['player_id'] as int).toList();
    if (playerIds.length < 2) return;

    // Shuffle players to ensure complete randomness
    playerIds.shuffle(Random());

    // Clear previous matches for a fresh generation if needed
    await db.delete('matches', where: 'tournament_id = ?', whereArgs: [tournamentId]);

    // Pair them up sequentially
    final batch = db.batch();
    for (int i = 0; i < playerIds.length - 1; i += 2) {
      batch.insert('matches', {
        'tournament_id': tournamentId,
        'player1_id': playerIds[i],
        'player2_id': playerIds[i + 1],
        'winner_id': null,
        'is_played': 0,
      });
    }

    // Handle odd number of players: Last player gets a bye (automatically wins or skips)
    // For simplicity in a basic round, we pair them up if even. 
    await batch.commit(noResult: true);
  }

  // 2. Fetch all generated matches for a tournament
  Future<List<MatchModel>> getMatchesForTournament(int tournamentId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT m.*, p1.name as player1_name, p2.name as player2_name 
      FROM matches m
      JOIN players p1 ON m.player1_id = p1.id
      JOIN players p2 ON m.player2_id = p2.id
      WHERE m.tournament_id = ?
    ''', [tournamentId]);

    return List.generate(results.length, (i) => MatchModel.fromMap(results[i]));
  }

  // 3. Simulate and Randomly Pick Winners
  Future<void> simulateMatchesRandomly(int tournamentId) async {
    final db = await _dbHelper.database;
    final matches = await getMatchesForTournament(tournamentId);
    final random = Random();

    final batch = db.batch();

    for (var match in matches) {
      if (match.isPlayed) continue;

      // Random outcome: 0 = Player 1 wins, 1 = Player 2 wins, 2 = Draw/Tie
      int outcome = random.nextInt(3);
      int? winnerId;
      double p1ScoreDelta = 0.0;
      double p2ScoreDelta = 0.0;

      if (outcome == 0) {
        winnerId = match.player1Id;
        p1ScoreDelta = 1.0;
      } else if (outcome == 1) {
        winnerId = match.player2Id;
        p2ScoreDelta = 1.0;
      } else {
        // Draw
        winnerId = null; 
        p1ScoreDelta = 0.5;
        p2ScoreDelta = 0.5;
      }

      // Update match row
      batch.update('matches', 
        {'winner_id': winnerId, 'is_played': 1},
        where: 'id = ?', 
        whereArgs: [match.id]
      );

      // Update tournament scores for rankings
      batch.execute('''
        UPDATE tournament_players 
        SET score = score + ? 
        WHERE tournament_id = ? AND player_id = ?
      ''', [p1ScoreDelta, tournamentId, match.player1Id]);

      batch.execute('''
        UPDATE tournament_players 
        SET score = score + ? 
        WHERE tournament_id = ? AND player_id = ?
      ''', [p2ScoreDelta, tournamentId, match.player2Id]);
    }

    await batch.commit(noResult: true);
  }

  // 4. Get Leaderboard Standings (Sorted by point scores)
  Future<List<Map<String, dynamic>>> getTournamentStandings(int tournamentId) async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT p.name, tp.score, p.rating
      FROM tournament_players tp
      JOIN players p ON tp.player_id = p.id
      WHERE tp.tournament_id = ?
      ORDER BY tp.score DESC, p.rating DESC
    ''', [tournamentId]);
  }
}