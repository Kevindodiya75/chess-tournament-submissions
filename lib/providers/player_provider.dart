import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../repositories/player_repository.dart';

final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return PlayerRepository();
});

final playerProvider =
    StateNotifierProvider<PlayerNotifier, AsyncValue<List<Player>>>(
  (ref) {
    return PlayerNotifier(ref.read(playerRepositoryProvider));
  },
);

class PlayerNotifier extends StateNotifier<AsyncValue<List<Player>>> {
  final PlayerRepository repository;

  PlayerNotifier(this.repository) : super(const AsyncLoading()) {
    loadPlayers();
  }

  Future<void> loadPlayers() async {
    state = const AsyncLoading();

    try {
      final players = await repository.getPlayers();
      state = AsyncData(players);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> addPlayer(Player player) async {
    await repository.addPlayer(player);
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