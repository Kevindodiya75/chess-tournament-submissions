import 'package:chess_tournament/database/database_helper.dart';
import 'package:chess_tournament/models/player.dart';

class PlayerRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insertPlayer(Player player) async {
    final db = await dbHelper.database;
    return await db.insert('players', player.toMap());
  }

  Future<List<Player>> getPlayers() async {
    final db = await dbHelper.database;

    final result = await db.query('players', orderBy: 'name ASC');

    return result.map((e) => Player.fromMap(e)).toList();
  }

  Future<int> updatePlayer(Player player) async {
    final db = await dbHelper.database;

    return await db.update(
      'players',
      player.toMap(),
      where: 'id=?',
      whereArgs: [player.id],
    );
  }

  Future<int> deletePlayer(int id) async {
    final db = await dbHelper.database;

    return await db.delete('players', where: 'id=?', whereArgs: [id]);
  }

  Future<int> getPlayerCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('SELECT COUNT(*) as count FROM players');

    return result.first['count'] as int;
  }
}
