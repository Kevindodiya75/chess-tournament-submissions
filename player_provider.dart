import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database_helper.dart';
import '../models/player.dart';

final playerProvider =
    StateNotifierProvider<PlayerNotifier, List<Player>>(
  (ref) => PlayerNotifier(),
);

class PlayerNotifier extends StateNotifier<List<Player>> {
  PlayerNotifier() : super([]) {
    loadPlayers();
  }

  final DatabaseHelper db = DatabaseHelper.instance;

  /// Load all players
  Future<void> loadPlayers() async {
    state = await db.getPlayers();
  }

  /// Add player
  Future<void> addPlayer(Player player) async {
    await db.insertPlayer(player);
    await loadPlayers();
  }

  /// Update player
  Future<void> updatePlayer(Player player) async {
    await db.updatePlayer(player);
    await loadPlayers();
  }

  /// Delete player
  Future<void> deletePlayer(int id) async {
    await db.deletePlayer(id);
    await loadPlayers();
  }

  /// Return all players
  Future<List<Player>> getAllPlayers() async {
    return await db.getPlayers();
  }

  /// Find player by ID from current state
  Player? getPlayerById(int id) {
    try {
      return state.firstWhere((player) => player.id == id);
    } catch (_) {
      return null;
    }
  }
}