import 'package:flutter/material.dart';

import '../../../models/player.dart';

class PlayerTile extends StatelessWidget {
  final Player player;

  final bool isSelected;

  final VoidCallback onTap;

  const PlayerTile({
    super.key,
    required this.player,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,

      child: CheckboxListTile(
        value: isSelected,

        onChanged: (_) => onTap(),

        secondary: CircleAvatar(
          child: Text(
            player.name[0].toUpperCase(),
          ),
        ),

        title: Text(player.name),

        subtitle: Text(
          "Age: ${player.age} | Rating: ${player.rating}",
        ),

        controlAffinity:
            ListTileControlAffinity.trailing,
      ),
    );
  }
}