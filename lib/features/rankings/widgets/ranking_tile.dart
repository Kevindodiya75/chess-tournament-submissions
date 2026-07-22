import 'package:flutter/material.dart';

import '../../../models/ranking.dart';

class RankingTile extends StatelessWidget {
  final Ranking ranking;

  const RankingTile({
    super.key,
    required this.ranking,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: 6,
      ),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _positionColor(
            ranking.rank,
          ),
          child: Text(
            "${ranking.rank}",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        title: Text(
          ranking.player.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            Text(
              "Wins : ${ranking.wins}",
            ),

            Text(
              "Rating : ${ranking.player.rating}",
            ),
          ],
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 18,
        ),
      ),
    );
  }

  Color _positionColor(int position) {
    switch (position) {
      case 1:
        return Colors.amber;

      case 2:
        return Colors.grey;

      case 3:
        return Colors.brown;

      default:
        return Colors.blue;
    }
  }
}