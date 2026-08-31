import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/player_model.dart';
import '../../data/repositories/player_repository_provider.dart';

class PlayerController extends AsyncNotifier<List<PlayerModel>> {
  @override
  FutureOr<List<PlayerModel>> build() async {
    // Initial fetch of players when the provider is first read
    return _fetchPlayers();
  }

  // Private helper to get the latest list from the database
  Future<List<PlayerModel>> _fetchPlayers() async {
    final repository = ref.read(playerRepositoryProvider);
    return await repository.getAllPlayers();
  }

  // CREATE: Add a player and refresh state
  Future<void> addPlayer(String name, int rating) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(playerRepositoryProvider);
      final newPlayer = PlayerModel(name: name, rating: rating);
      await repository.insertPlayer(newPlayer);
      return _fetchPlayers();
    });
  }

  // UPDATE: Edit a player and refresh state
  Future<void> editPlayer(PlayerModel updatedPlayer) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(playerRepositoryProvider);
      await repository.updatePlayer(updatedPlayer);
      return _fetchPlayers();
    });
  }

  // DELETE: Remove a player and refresh state
  Future<void> removePlayer(int id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(playerRepositoryProvider);
      await repository.deletePlayer(id);
      return _fetchPlayers();
    });
  }
}

// Expose the controller to the presentation layer
final playerControllerProvider =
    AsyncNotifierProvider<PlayerController, List<PlayerModel>>(() {
  return PlayerController();
});