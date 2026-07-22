import '../models/player.dart';
import '../repositories/player_repository.dart';

class PlayerService {
  final PlayerRepository _repository = PlayerRepository();

  Future<List<Player>> getAllPlayers() async {
    return await _repository.getPlayers();
  }

  Future<void> addPlayer(Player player) async {
    await _repository.addPlayer(player);
  }

  Future<void> updatePlayer(Player player) async {
    await _repository.updatePlayer(player);
  }

  Future<void> deletePlayer(int id) async {
    await _repository.deletePlayer(id);
  }

  Future<Player?> getPlayerById(int id) async {
    return await _repository.getPlayerById(id);
  }
}