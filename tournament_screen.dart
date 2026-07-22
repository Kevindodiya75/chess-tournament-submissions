import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tournament_provider.dart';
import '../widgets/tournament_card.dart';
import 'add_tournament_screen.dart';
import 'tournament_players_screen.dart';

class TournamentScreen extends ConsumerWidget {
  const TournamentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final tournaments = ref.watch(tournamentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tournaments"),
        centerTitle: true,
      ),

      body: tournaments.isEmpty
          ? const Center(
              child: Text(
                "No Tournament Found",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: tournaments.length,
              itemBuilder: (_, index) {

                final tournament =
                    tournaments[index];

                return TournamentCard(

                  tournament: tournament,

                  onOpen: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TournamentPlayersScreen(
                          tournament:
                              tournament,
                        ),
                      ),
                    );
                  },

                  onEdit: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddTournamentScreen(
                          tournament:
                              tournament,
                        ),
                      ),
                    );
                  },

                  onDelete: () async {

                    final delete =
                        await showDialog<bool>(
                      context: context,
                      builder: (_) =>
                          AlertDialog(

                        title: const Text(
                            "Delete Tournament"),

                        content: Text(
                          "Delete ${tournament.name} ?",
                        ),

                        actions: [

                          TextButton(
                            onPressed: () {
                              Navigator.pop(
                                  context,
                                  false);
                            },
                            child:
                                const Text("Cancel"),
                          ),

                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(
                                  context,
                                  true);
                            },
                            child:
                                const Text("Delete"),
                          ),

                        ],
                      ),
                    );

                    if (delete == true) {

                      ref
                          .read(
                              tournamentProvider
                                  .notifier)
                          .deleteTournament(
                              tournament.id!);
                    }
                  },
                );
              },
            ),

      floatingActionButton:
          FloatingActionButton(
        child: const Icon(Icons.add),

        onPressed: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddTournamentScreen(),
            ),
          );
        },
      ),
    );
  }
}