import 'package:flutter/material.dart';

class MatchCard extends StatelessWidget {
  final String playerOne;
  final String playerTwo;
  final String winner;
  final int round;

  const MatchCard({
    super.key,
    required this.playerOne,
    required this.playerTwo,
    required this.winner,
    required this.round,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text("$round"),
        ),
        title: Text("$playerOne  VS  $playerTwo"),
        subtitle: Text(
          "Winner: $winner",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}