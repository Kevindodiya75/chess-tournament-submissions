import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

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
      version: 2,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Players
    await db.execute('''
    CREATE TABLE players(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      age INTEGER NOT NULL,
      rating INTEGER NOT NULL,
      country TEXT NOT NULL
    )
  ''');

    // Tournaments
    await db.execute('''
    CREATE TABLE tournaments(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      location TEXT NOT NULL,
      date TEXT NOT NULL
    )
  ''');

    // Tournament Players
    await db.execute('''
    CREATE TABLE tournament_players(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tournamentId INTEGER NOT NULL,
      playerId INTEGER NOT NULL
    )
  ''');

    // Matches
    await db.execute('''
    CREATE TABLE matches(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tournamentId INTEGER NOT NULL,
      player1Id INTEGER NOT NULL,
      player2Id INTEGER NOT NULL,
      winnerId INTEGER NOT NULL,
      round INTEGER NOT NULL
    )
  ''');
  }
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}