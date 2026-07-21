import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database_helper.dart';
import '../models/player.dart';

// Holds the list of all players and the actions to change it.
// The screen watches this provider and rebuilds when the list changes.
class PlayersNotifier extends AsyncNotifier<List<Player>> {
  DatabaseHelper get _db => DatabaseHelper.instance;

  @override
  Future<List<Player>> build() {
    return _db.getPlayers();
  }

  Future<void> _reload() async {
    state = await AsyncValue.guard(_db.getPlayers);
  }

  Future<void> addPlayer(String name) async {
    await _db.insertPlayer(Player(name: name));
    await _reload();
  }

  Future<void> renamePlayer(Player player, String newName) async {
    await _db.updatePlayer(Player(id: player.id, name: newName));
    await _reload();
  }

  Future<void> deletePlayer(int id) async {
    await _db.deletePlayer(id);
    await _reload();
  }
}

final playersProvider =
    AsyncNotifierProvider<PlayersNotifier, List<Player>>(PlayersNotifier.new);
