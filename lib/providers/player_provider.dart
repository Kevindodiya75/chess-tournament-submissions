import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/player.dart';

class PlayerNotifier extends StateNotifier<List<Player>> {
  PlayerNotifier() : super([]) {
    loadPlayers();
  }

  final _db = DatabaseHelper.instance;

  Future<void> loadPlayers() async {
    final maps = await _db.getPlayers();
    state = maps.map((m) => Player.fromMap(m)).toList();
  }

  Future<void> addPlayer(Player player) async {
    await _db.insertPlayer(player.toMap());
    await loadPlayers();
  }

  Future<void> updatePlayer(Player player) async {
    await _db.updatePlayer(player.toMap());
    await loadPlayers();
  }

  Future<void> deletePlayer(int id) async {
    await _db.deletePlayer(id);
    await loadPlayers();
  }
}

final playerListProvider = StateNotifierProvider<PlayerNotifier, List<Player>>((ref) {
  return PlayerNotifier();
});
