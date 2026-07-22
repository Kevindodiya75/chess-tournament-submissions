import 'package:flutter/material.dart';

import '../models/ranking.dart';

class RankingCard extends StatelessWidget {
  final Ranking ranking;

  const RankingCard({
    super.key,
    required this.ranking,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.person;

    if (ranking.rank == 1) {
      icon = Icons.emoji_events;
    } else if (ranking.rank == 2) {
      icon = Icons.workspace_premium;
    } else if (ranking.rank == 3) {
      icon = Icons.military_tech;
    }

    return Card(
      child: ListTile(
        leading: Icon(
          icon,
          size: 35,
        ),
        title: Text(ranking.player.name),
        subtitle: Text(
          "Wins: ${ranking.wins} | Losses: ${ranking.losses}",
        ),
        trailing: Text(
          "#${ranking.rank}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }
}