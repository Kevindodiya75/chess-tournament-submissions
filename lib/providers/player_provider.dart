import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/player.dart';

class PlayerNotifier extends StateNotifier<List<Player>> {
  PlayerNotifier() : super([]) {
    loadPlayers();
  }

  Future<void> loadPlayers() async {
    final Database db = await DatabaseHelper.instance.database;

    final List<Map<String, dynamic>> maps =
        await db.query('players', orderBy: 'id DESC');

    state = maps.map((e) => Player.fromMap(e)).toList();
  }

  Future<void> addPlayer(Player player) async {
    final Database db = await DatabaseHelper.instance.database;

    await db.insert('players', player.toMap());

    await loadPlayers();
  }

  Future<void> deletePlayer(int id) async {
    final Database db = await DatabaseHelper.instance.database;

    await db.delete(
      'players',
      where: 'id=?',
      whereArgs: [id],
    );

    await loadPlayers();
  }

  Future<void> updatePlayer(Player player) async {
    final Database db = await DatabaseHelper.instance.database;

    await db.update(
      'players',
      player.toMap(),
      where: 'id=?',
      whereArgs: [player.id],
    );

    await loadPlayers();
  }
}

final playerProvider =
    StateNotifierProvider<PlayerNotifier, List<Player>>((ref) {
  return PlayerNotifier();
});