import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/player.dart';
import '../repositories/player_repository.dart';

final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return PlayerRepository();
});

final playerProvider =
    StateNotifierProvider<PlayerNotifier, List<Player>>((ref) {
  return PlayerNotifier(ref.read(playerRepositoryProvider));
});

class PlayerNotifier extends StateNotifier<List<Player>> {
  final PlayerRepository repository;

  PlayerNotifier(this.repository) : super([]) {
    loadPlayers();
  }

  Future<void> loadPlayers() async {
    state = await repository.getPlayers();
  }

  Future<void> addPlayer(Player player) async {
    await repository.insertPlayer(player);
    await loadPlayers();
  }

  Future<void> updatePlayer(Player player) async {
    await repository.updatePlayer(player);
    await loadPlayers();
  }

  Future<void> deletePlayer(int id) async {
    await repository.deletePlayer(id);
    await loadPlayers();
  }
}