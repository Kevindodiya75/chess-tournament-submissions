import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../models/tournament.dart';
import '../../../providers/player_provider.dart';
import '../../../providers/tournament_provider.dart';

class TournamentDetailsScreen extends ConsumerWidget {
  final Tournament tournament;

  const TournamentDetailsScreen({
    super.key,
    required this.tournament,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersAsync = ref.watch(playerProvider);

    return Scaffold(
      appBar: const CustomAppBar(
        title: "Tournament Details",
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text("Add Players"),
        onPressed: () {
          context.push(
            AppRoutes.addPlayers,
            extra: tournament,
          );
        },
      ),

      body: playersAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),

        error: (error, stack) =>
            Center(child: Text(error.toString())),

        data: (players) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                const CircleAvatar(
                  radius: 50,
                  child: Icon(
                    Icons.emoji_events,
                    size: 55,
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: Text(
                    tournament.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [

                        _infoRow(
                          Icons.location_on,
                          "Location",
                          tournament.location,
                        ),

                        const Divider(),

                        _infoRow(
                          Icons.calendar_month,
                          "Date",
                          DateFormatter.format(
                            DateFormatter.parse(
                              tournament.date,
                            ),
                          ),
                        ),

                        const Divider(),

                        _infoRow(
                          Icons.people,
                          "Available Players",
                          players.length.toString(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
                  label: const Text("Assign Players"),
                  onPressed: () {
                    context.push(
                      AppRoutes.addPlayers,
                      extra: tournament,
                    );
                  },
                ),

                const SizedBox(height: 15),

                ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit Tournament"),
                  onPressed: () {
                    context.push(
                      AppRoutes.editTournament,
                      extra: tournament,
                    );
                  },
                ),

                const SizedBox(height: 15),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.delete),
                  label: const Text("Delete Tournament"),
                  onPressed: () async {

                    final confirm =
                        await ConfirmationDialog.show(
                      context: context,
                      title: "Delete Tournament",
                      message:
                          "Delete '${tournament.name}' ?",
                    );

                    if (confirm == true) {

                      await ref
                          .read(
                              tournamentProvider.notifier)
                          .deleteTournament(
                            tournament.id!,
                          );

                      if (context.mounted) {

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Tournament deleted successfully",
                            ),
                          ),
                        );

                        context.go(
                          AppRoutes.tournamentList,
                        );
                      }
                    }
                  },
                ),

                const SizedBox(height: 30),

                const Divider(),

                const Text(
                  "Tournament Workflow",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                const ListTile(
                  leading: Icon(Icons.looks_one),
                  title: Text("Create Tournament"),
                ),

                const ListTile(
                  leading: Icon(Icons.looks_two),
                  title: Text("Assign Players"),
                ),

                const ListTile(
                  leading: Icon(Icons.looks_3),
                  title: Text("Generate Matches"),
                ),

                const ListTile(
                  leading: Icon(Icons.looks_4),
                  title: Text("View Match History"),
                ),

                const ListTile(
                  leading: Icon(Icons.looks_5),
                  title: Text("View Rankings"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [

        Icon(icon),

        const SizedBox(width: 15),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
            ),
          ),
        ),

        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}