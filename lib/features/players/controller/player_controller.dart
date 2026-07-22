import '../../../models/player.dart';
import '../../../services/player_service.dart';

class PlayerController {
  final PlayerService _service = PlayerService();

  Future<List<Player>> getPlayers() async {
    return await _service.getAllPlayers();
  }

  Future<void> addPlayer(Player player) async {
    await _service.addPlayer(player);
  }

  Future<void> updatePlayer(Player player) async {
    await _service.updatePlayer(player);
  }

  Future<void> deletePlayer(int id) async {
    await _service.deletePlayer(id);
  }

  Future<Player?> getPlayer(int id) async {
    return await _service.getPlayerById(id);
  }
}