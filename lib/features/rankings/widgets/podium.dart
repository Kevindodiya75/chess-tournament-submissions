import 'package:flutter/material.dart';

import '../../../models/ranking.dart';

class Podium extends StatelessWidget {
  final List<Ranking> rankings;

  const Podium({
    super.key,
    required this.rankings,
  });

  @override
  Widget build(BuildContext context) {
    if (rankings.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const Text(
              "🏆 Winners Podium",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [

                if (rankings.length >= 2)
                  Expanded(
                    child: _podiumPlayer(
                      ranking: rankings[1],
                      height: 120,
                      color: Colors.grey,
                      medal: "🥈",
                    ),
                  ),

                if (rankings.isNotEmpty)
                  Expanded(
                    child: _podiumPlayer(
                      ranking: rankings[0],
                      height: 170,
                      color: Colors.amber,
                      medal: "🥇",
                    ),
                  ),

                if (rankings.length >= 3)
                  Expanded(
                    child: _podiumPlayer(
                      ranking: rankings[2],
                      height: 90,
                      color: Colors.brown,
                      medal: "🥉",
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _podiumPlayer({
    required Ranking ranking,
    required double height,
    required Color color,
    required String medal,
  }) {
    return Column(
      children: [

        CircleAvatar(
          radius: 28,
          backgroundColor: color,
          child: Text(
            ranking.player.name[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          ranking.player.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(
          "${ranking.wins} Wins",
        ),

        const SizedBox(height: 10),

        Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            medal,
            style: const TextStyle(fontSize: 28),
          ),
        ),
      ],
    );
  }
}