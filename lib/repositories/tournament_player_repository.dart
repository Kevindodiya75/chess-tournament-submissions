import 'package:chess_tournament/database/database_helper.dart';

class TournamentPlayerRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<void> registerPlayer(int tournamentId, int playerId) async {
    final db = await dbHelper.database;

    await db.insert('tournament_players', {
      'tournamentId': tournamentId,
      'playerId': playerId,
    });
  }

  Future<List<int>> getRegisteredPlayerIds(int tournamentId) async {
    final db = await dbHelper.database;

    final result = await db.query(
      'tournament_players',
      where: 'tournamentId = ?',
      whereArgs: [tournamentId],
    );

    return result.map((e) => e['playerId'] as int).toList();
  }

  Future<void> clearTournamentPlayers(int tournamentId) async {
    final db = await dbHelper.database;

    await db.delete(
      'tournament_players',
      where: 'tournamentId = ?',
      whereArgs: [tournamentId],
    );
  }

  Future<List<Map<String, dynamic>>> getRegisteredPlayers(
    int tournamentId,
  ) async {
    final db = await dbHelper.database;

    final result = await db.rawQuery(
      '''
    SELECT players.*
    FROM players
    INNER JOIN tournament_players
    ON players.id = tournament_players.playerId
    WHERE tournament_players.tournamentId = ?
    ORDER BY players.rating DESC
  ''',
      [tournamentId],
    );

    return result;
  }
}
