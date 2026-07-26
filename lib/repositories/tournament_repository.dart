import 'package:chess_tournament/database/database_helper.dart';
import 'package:chess_tournament/models/tournament.dart';

class TournamentRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insertTournament(Tournament tournament) async {
    final db = await dbHelper.database;

    return await db.insert('tournaments', tournament.toMap());
  }

  Future<List<Tournament>> getTournaments() async {
    final db = await dbHelper.database;

    final result = await db.query('tournaments', orderBy: 'name ASC');

    return result.map((e) => Tournament.fromMap(e)).toList();
  }

  Future<int> updateTournament(Tournament tournament) async {
    final db = await dbHelper.database;

    return await db.update(
      'tournaments',
      tournament.toMap(),
      where: 'id = ?',
      whereArgs: [tournament.id],
    );
  }

  Future<int> deleteTournament(int id) async {
    final db = await dbHelper.database;

    return await db.delete('tournaments', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getTournamentCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tournaments',
    );

    return result.first['count'] as int;
  }
}
