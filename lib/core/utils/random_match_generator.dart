import 'dart:math';

import '../../models/player.dart';

class RandomMatchGenerator {
  RandomMatchGenerator._();

  static List<List<Player>> generate(List<Player> players) {
    final shuffled = List<Player>.from(players);

    shuffled.shuffle(Random());

    final List<List<Player>> matches = [];

    for (int i = 0; i < shuffled.length - 1; i += 2) {
      matches.add([
        shuffled[i],
        shuffled[i + 1],
      ]);
    }

    return matches;
  }

  static Player chooseWinner(Player player1, Player player2) {
    return Random().nextBool() ? player1 : player2;
  }
}