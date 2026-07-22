import 'package:flutter/material.dart';

import '../../../models/player.dart';

class WinnerCard extends StatelessWidget {
  final Player player;
  final int position;

  const WinnerCard({
    super.key,
    required this.player,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (position) {
      case 1:
        icon = Icons.emoji_events;
        color = Colors.amber;
        break;

      case 2:
        icon = Icons.workspace_premium;
        color = Colors.grey;
        break;

      case 3:
        icon = Icons.military_tech;
        color = Colors.brown;
        break;

      default:
        icon = Icons.person;
        color = Colors.blue;
    }

    return Card(
      elevation: 5,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(
            "$position",
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        ),

        title: Text(
          player.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          "Rating : ${player.rating}",
        ),

        trailing: Icon(
          icon,
          color: color,
          size: 32,
        ),
      ),
    );
  }
}