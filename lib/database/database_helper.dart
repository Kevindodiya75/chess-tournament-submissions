import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/player.dart';
import '../models/tournament.dart';
import '../models/match.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('chess.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
        await db.execute('''
CREATE TABLE Player(
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT,
age INTEGER,
country TEXT,
rating INTEGER
)
''');

    await db.execute('''
CREATE TABLE Tournament(
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT,
location TEXT,
date TEXT
)
''');

    await db.execute('''
CREATE TABLE MatchResult(
id INTEGER PRIMARY KEY AUTOINCREMENT,
player1 INTEGER,
player2 INTEGER,
winner INTEGER,
tournamentId INTEGER
)
''');

  }
  Future<int> insertPlayer(Player player) async {
  final db = await database;

  return await db.insert(
    'Player',
    player.toMap(),
  );
}

Future<List<Player>> getPlayers() async {
  final db = await database;

  final result = await db.query('Player');

  return result.map((e) => Player.fromMap(e)).toList();
}

Future<int> updatePlayer(Player player) async {
  final db = await database;

  return await db.update(
    'Player',
    player.toMap(),
    where: 'id = ?',
    whereArgs: [player.id],
  );
}

Future<int> deletePlayer(int id) async {
  final db = await database;

  return await db.delete(
    'Player',
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<int> insertTournament(Tournament tournament) async {
  final db = await database;

  return await db.insert(
    'Tournament',
    tournament.toMap(),
  );
}

Future<List<Tournament>> getTournaments() async {
  final db = await database;

  final result = await db.query('Tournament');

  return result.map((e) => Tournament.fromMap(e)).toList();
}

Future<int> updateTournament(Tournament tournament) async {
  final db = await database;

  return await db.update(
    'Tournament',
    tournament.toMap(),
    where: 'id = ?',
    whereArgs: [tournament.id],
  );
}

Future<int> deleteTournament(int id) async {
  final db = await database;

  return await db.delete(
    'Tournament',
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<int> insertMatch(MatchResult match) async {
  final db = await database;

  return await db.insert(
    'MatchResult',
    match.toMap(),
  );
}

Future<List<MatchResult>> getMatches() async {
  final db = await database;

  final result = await db.query('MatchResult');

  return result.map((e) => MatchResult.fromMap(e)).toList();
}

Future<int> deleteMatch(int id) async {
  final db = await database;

  return await db.delete(
    'MatchResult',
    where: 'id = ?',
    whereArgs: [id],
  );
}

}