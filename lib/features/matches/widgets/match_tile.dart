import 'package:flutter/material.dart';

import '../../../models/match.dart';
import '../../../models/player.dart';

class MatchTile extends StatelessWidget {
  final MatchModel match;
  final Player playerOne;
  final Player? playerTwo;
  final Player winner;

  const MatchTile({
    super.key,
    required this.match,
    required this.playerOne,
    required this.playerTwo,
    required this.winner,
  });

  @override
  Widget build(BuildContext context) {
    final bool isBye = playerTwo == null;

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: 8,
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Row(
              children: [

                const Icon(
                  Icons.sports_esports,
                  color: Colors.blue,
                ),

                const SizedBox(width: 10),

                Text(
                  "Round ${match.round}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),

            const Divider(),

            if (isBye)

              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(playerOne.name),
                subtitle: const Text(
                  "BYE (Automatically Advanced)",
                ),
                trailing: const Chip(
                  label: Text("Winner"),
                ),
              )

            else

              Column(
                children: [

                  _playerRow(
                    playerOne,
                    winner.id == playerOne.id,
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 10,
                    ),
                    child: Text(
                      "VS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  _playerRow(
                    playerTwo!,
                    winner.id == playerTwo!.id,
                  ),
                ],
              ),

            const Divider(),

            Row(
              children: [

                const Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    "Winner : ${winner.name}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _playerRow(
    Player player,
    bool isWinner,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWinner
            ? Colors.green.shade100
            : Colors.grey.shade100,
        borderRadius:
            BorderRadius.circular(10),
      ),
      child: Row(
        children: [

          CircleAvatar(
            child: Text(
              player.name[0].toUpperCase(),
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              player.name,
            ),
          ),

          Text(
            "⭐ ${player.rating}",
          ),

          if (isWinner)

            const Padding(
              padding:
                  EdgeInsets.only(left: 10),
              child: Icon(
                Icons.emoji_events,
                color: Colors.amber,
              ),
            ),
        ],
      ),
    );
  }
}