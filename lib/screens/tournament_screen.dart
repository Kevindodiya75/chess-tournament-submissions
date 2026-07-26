import 'package:chess_tournament/screens/tournament_players_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/tournament_provider.dart';

import '../repositories/tournament_player_repository.dart';
import '../repositories/match_repository.dart';
import '../models/match.dart';
import 'match_screen.dart';

class TournamentScreen extends ConsumerWidget {
  const TournamentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournaments = ref.watch(tournamentProvider);
    final sortedTournaments = [...tournaments];

    sortedTournaments.sort((a, b) {
      DateTime parseDate(String date) {
        final parts = date.split('/');
        return DateTime(
          int.parse(parts[2]), // year
          int.parse(parts[1]), // month
          int.parse(parts[0]), // day
        );
      }

      return parseDate(a.date).compareTo(parseDate(b.date));
    });

    return Scaffold(
      appBar: AppBar(title: const Text("Tournaments")),
      body: tournaments.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "No Tournaments Yet",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text("Tap + to create your first tournament"),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 70),
              itemCount: sortedTournaments.length,
              itemBuilder: (context, index) {
                final tournament = sortedTournaments[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(child: Icon(Icons.emoji_events)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tournament.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(tournament.location),
                                  Text(
                                    "${tournament.date} • ${tournament.format}",
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Align(
                          alignment: Alignment.centerRight,
                          child: PopupMenuButton<String>(
                            onSelected: (value) async {
                              switch (value) {
                                case 'players':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TournamentPlayersScreen(
                                        tournament: tournament,
                                      ),
                                    ),
                                  );
                                  break;

                                case 'generate':
                                  if (tournament.id == null) return;

                                  final playerRepo =
                                      TournamentPlayerRepository();
                                  final matchRepo = MatchRepository();

                                  final players = await playerRepo
                                      .getRegisteredPlayers(tournament.id!);

                                  if (players.length < 2) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "At least 2 players are required.",
                                          ),
                                        ),
                                      );
                                    }
                                    return;
                                  }

                                  await matchRepo.deleteTournamentMatches(
                                    tournament.id!,
                                  );

                                  for (int i = 0; i < players.length; i += 2) {
                                    final player1 = players[i];

                                    if (i + 1 < players.length) {
                                      final player2 = players[i + 1];

                                      await matchRepo.insertMatch(
                                        ChessMatch(
                                          tournamentId: tournament.id!,
                                          player1: player1['name'],
                                          player2: player2['name'],
                                          winner: null,
                                          round: "Round 1",
                                        ),
                                      );
                                    } else {
                                      // Last player gets a BYE
                                      await matchRepo.insertMatch(
                                        ChessMatch(
                                          tournamentId: tournament.id!,
                                          player1: player1['name'],
                                          player2: "BYE",
                                          winner: player1['name'],
                                          round: "Round 1",
                                        ),
                                      );
                                    }
                                  }

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Matches generated successfully!",
                                        ),
                                      ),
                                    );
                                  }
                                  break;

                                case 'matches':
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          MatchScreen(tournament: tournament),
                                    ),
                                  );
                                  break;

                                case 'edit':
                                  _showTournamentDialog(
                                    context,
                                    ref,
                                    tournament: tournament,
                                  );
                                  break;

                                case 'delete':
                                  _showDeleteDialog(context, ref, tournament);
                                  break;
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'players',
                                child: Text('Manage Players'),
                              ),
                              PopupMenuItem(
                                value: 'generate',
                                child: Text('Generate Matches'),
                              ),
                              PopupMenuItem(
                                value: 'matches',
                                child: Text('View Matches'),
                              ),
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit Tournament'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete Tournament'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showTournamentDialog(context, ref);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showTournamentDialog(
    BuildContext context,
    WidgetRef ref, {
    Tournament? tournament,
  }) async {
    final nameController = TextEditingController(text: tournament?.name ?? '');

    final locationController = TextEditingController(
      text: tournament?.location ?? '',
    );

    final dateController = TextEditingController(text: tournament?.date ?? '');

    String selectedFormat = tournament?.format ?? 'Round Robin';

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                tournament == null ? 'Add Tournament' : 'Edit Tournament',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        label: RichText(
                          text: const TextSpan(
                            text: "Tournament Name",
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                            children: [
                              TextSpan(
                                text: " *",
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: locationController,
                      decoration: InputDecoration(
                        label: RichText(
                          text: const TextSpan(
                            text: "Location",
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                            children: [
                              TextSpan(
                                text: " *",
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: dateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        label: RichText(
                          text: const TextSpan(
                            text: "Date",
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                            children: [
                              TextSpan(
                                text: " *",
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                        suffixIcon: const Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        final today = DateTime.now();

                        DateTime initialDate;

                        if (tournament != null && tournament.date.isNotEmpty) {
                          try {
                            final parts = tournament.date.split('/');
                            final existingDate = DateTime(
                              int.parse(parts[2]),
                              int.parse(parts[1]),
                              int.parse(parts[0]),
                            );

                            initialDate = existingDate.isBefore(today)
                                ? DateTime(today.year, today.month, today.day)
                                : existingDate;
                          } catch (_) {
                            initialDate = DateTime(
                              today.year,
                              today.month,
                              today.day,
                            );
                          }
                        } else {
                          initialDate = DateTime(
                            today.year,
                            today.month,
                            today.day,
                          );
                        }

                        final picked = await showDatePicker(
                          context: context,
                          initialDate: initialDate,
                          firstDate: DateTime(
                            today.year,
                            today.month,
                            today.day,
                          ),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          dateController.text =
                              "${picked.day}/${picked.month}/${picked.year}";
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      value: selectedFormat,
                      decoration: InputDecoration(
                        label: RichText(
                          text: const TextSpan(
                            text: "Format",
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                            children: [
                              TextSpan(
                                text: " *",
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Round Robin',
                          child: Text('Round Robin'),
                        ),
                        DropdownMenuItem(
                          value: 'Knockout',
                          child: Text('Knockout'),
                        ),
                        DropdownMenuItem(value: 'Swiss', child: Text('Swiss')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedFormat = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty ||
                        locationController.text.trim().isEmpty ||
                        dateController.text.trim().isEmpty ||
                        selectedFormat.trim().isEmpty) {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Missing Information"),
                          content: const Text(
                            "Please fill all required fields.",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("OK"),
                            ),
                          ],
                        ),
                      );

                      return;
                    }

                    final newTournament = Tournament(
                      id: tournament?.id,
                      name: nameController.text.trim(),
                      location: locationController.text.trim(),
                      date: dateController.text.trim(),
                      format: selectedFormat,
                    );

                    if (tournament == null) {
                      await ref
                          .read(tournamentProvider.notifier)
                          .addTournament(newTournament);
                    } else {
                      await ref
                          .read(tournamentProvider.notifier)
                          .updateTournament(newTournament);
                    }

                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: Text(tournament == null ? 'Save' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    Tournament tournament,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Tournament"),
        content: Text("Are you sure you want to delete '${tournament.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(tournamentProvider.notifier)
                  .deleteTournament(tournament.id!);

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
