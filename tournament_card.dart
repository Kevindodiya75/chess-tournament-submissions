import 'package:flutter/material.dart';

import '../models/tournament.dart';

class TournamentCard extends StatelessWidget {
  final Tournament tournament;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  const TournamentCard({
    super.key,
    required this.tournament,
    required this.onEdit,
    required this.onDelete,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [

                  const Icon(
                    Icons.emoji_events,
                    color: Colors.orange,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      tournament.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [

                  const Icon(Icons.location_on, size: 18),

                  const SizedBox(width: 5),

                  Text(tournament.location),

                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [

                  const Icon(Icons.calendar_today, size: 18),

                  const SizedBox(width: 5),

                  Text(tournament.date),

                ],
              ),

              const Divider(height: 25),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.end,
                children: [

                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: onEdit,
                  ),

                  IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: onDelete,
                  ),

                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}