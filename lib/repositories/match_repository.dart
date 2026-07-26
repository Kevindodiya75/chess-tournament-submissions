import 'package:chess_tournament/database/database_helper.dart';
import '../models/match.dart';

class MatchRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insertMatch(ChessMatch match) async {
    final db = await dbHelper.database;

    return await db.insert('matches', match.toMap());
  }

  Future<List<ChessMatch>> getMatchesByTournament(int tournamentId) async {
    final db = await dbHelper.database;

    final result = await db.query(
      'matches',
      where: 'tournamentId = ?',
      whereArgs: [tournamentId],
    );

    return result.map((e) => ChessMatch.fromMap(e)).toList();
  }

  Future<void> updateWinner(int matchId, String winner) async {
    final db = await dbHelper.database;

    await db.update(
      'matches',
      {'winner': winner},
      where: 'id = ?',
      whereArgs: [matchId],
    );
  }

  Future<void> deleteTournamentMatches(int tournamentId) async {
    final db = await dbHelper.database;

    await db.delete(
      'matches',
      where: 'tournamentId = ?',
      whereArgs: [tournamentId],
    );
  }

  Future<int> getMatchCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('SELECT COUNT(*) as count FROM matches');

    return result.first['count'] as int;
  }

  Future<int> getCompletedMatchCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('''
    SELECT COUNT(*) as count
    FROM matches
    WHERE winner IS NOT NULL
    ''');

    return result.first['count'] as int;
  }

  Future<int> getPendingMatchCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('''
    SELECT COUNT(*) as count
    FROM matches
    WHERE winner IS NULL
    ''');

    return result.first['count'] as int;
  }
}
