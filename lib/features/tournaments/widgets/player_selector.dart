import 'package:flutter/material.dart';

import '../../../models/player.dart';

class PlayerSelector extends StatelessWidget {
  final Player player;
  final bool selected;
  final VoidCallback onChanged;

  const PlayerSelector({
    super.key,
    required this.player,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: CheckboxListTile(
        value: selected,
        onChanged: (_) => onChanged(),
        secondary: CircleAvatar(
          child: Text(
            player.name[0].toUpperCase(),
          ),
        ),
        title: Text(player.name),
        subtitle: Text(
          "Age: ${player.age} • Rating: ${player.rating}",
        ),
        controlAffinity:
            ListTileControlAffinity.trailing,
      ),
    );
  }
}