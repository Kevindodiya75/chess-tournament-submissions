import 'package:flutter/material.dart';

import '../../../models/tournament.dart';
import '../../../core/utils/date_formatter.dart';

class TournamentTile extends StatelessWidget {
  final Tournament tournament;
  final bool selected;
  final VoidCallback onTap;

  const TournamentTile({
    super.key,
    required this.tournament,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: selected ? 5 : 2,
      child: ListTile(
        onTap: onTap,

        leading: CircleAvatar(
          backgroundColor:
              selected
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
          child: Icon(
            Icons.emoji_events,
            color: selected
                ? Colors.white
                : Colors.black,
          ),
        ),

        title: Text(
          tournament.name,
        ),

        subtitle: Text(
          "${tournament.location}\n${DateFormatter.format(DateFormatter.parse(tournament.date))}",
        ),

        isThreeLine: true,

        trailing: selected
            ? const Icon(
                Icons.check_circle,
                color: Colors.green,
              )
            : null,
      ),
    );
  }
}