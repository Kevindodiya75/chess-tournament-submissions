import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'chess_tournament.db');
    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''CREATE TABLE players(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        rating INTEGER NOT NULL DEFAULT 1000
      )''');
      await db.execute('''CREATE TABLE tournaments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'upcoming'
      )''');
      await db.execute('''CREATE TABLE tournament_players(
        tournament_id INTEGER NOT NULL,
        player_id INTEGER NOT NULL,
        PRIMARY KEY(tournament_id, player_id),
        FOREIGN KEY(tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
        FOREIGN KEY(player_id) REFERENCES players(id) ON DELETE CASCADE
      )''');
      await db.execute('''CREATE TABLE matches(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tournament_id INTEGER NOT NULL,
        player1_id INTEGER NOT NULL,
        player2_id INTEGER NOT NULL,
        winner_id INTEGER NOT NULL,
        round INTEGER NOT NULL,
        played_at TEXT NOT NULL,
        FOREIGN KEY(tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE
      )''');
    }, onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    });
  }

  Future<List<Map<String, Object?>>> query(String table, {String? where, List<Object?>? whereArgs, String? orderBy}) async =>
      (await database).query(table, where: where, whereArgs: whereArgs, orderBy: orderBy);

  Future<int> insert(String table, Map<String, Object?> values) async => (await database).insert(table, values);
  Future<int> update(String table, Map<String, Object?> values, {required String where, required List<Object?> whereArgs}) async =>
      (await database).update(table, values, where: where, whereArgs: whereArgs);
  Future<int> delete(String table, {required String where, required List<Object?> whereArgs}) async =>
      (await database).delete(table, where: where, whereArgs: whereArgs);

  Future<void> addPlayerToTournament(int tournamentId, int playerId) async {
    await (await database).insert('tournament_players', {'tournament_id': tournamentId, 'player_id': playerId}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removePlayerFromTournament(int tournamentId, int playerId) async {
    await (await database).delete('tournament_players', where: 'tournament_id = ? AND player_id = ?', whereArgs: [tournamentId, playerId]);
  }

  Future<List<Map<String, Object?>>> tournamentPlayers(int tournamentId) async =>
      (await database).rawQuery('''SELECT p.* FROM players p JOIN tournament_players tp ON p.id = tp.player_id WHERE tp.tournament_id = ? ORDER BY p.name''', [tournamentId]);

  Future<List<Map<String, Object?>>> matchesForTournament(int tournamentId) async =>
      (await database).query('matches', where: 'tournament_id = ?', whereArgs: [tournamentId], orderBy: 'round ASC, id ASC');
}
