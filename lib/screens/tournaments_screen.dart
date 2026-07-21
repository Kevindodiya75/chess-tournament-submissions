import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/tournaments_provider.dart';
import '../widgets/dialogs.dart';
import 'tournament_detail_screen.dart';

// Shows every tournament and lets the user add, rename or delete them.
// Tapping a tournament opens its detail screen.
class TournamentsScreen extends ConsumerWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentsValue = ref.watch(tournamentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tournaments')),
      body: tournamentsValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (tournaments) {
          if (tournaments.isEmpty) {
            return const Center(
              child: Text('No tournaments yet. Add one below.'),
            );
          }
          return ListView.builder(
            itemCount: tournaments.length,
            itemBuilder: (context, index) {
              final tournament = tournaments[index];
              return ListTile(
                leading: const Icon(Icons.emoji_events),
                title: Text(tournament.name),
                subtitle: Text(
                  tournament.isCompleted ? 'Completed' : 'Pending',
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          TournamentDetailScreen(tournament: tournament),
                    ),
                  );
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _edit(context, ref, tournament),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(context, ref, tournament),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = await askForText(context, title: 'Add Tournament');
    if (name != null && name.isNotEmpty) {
      await ref.read(tournamentsProvider.notifier).addTournament(name);
    }
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Tournament tournament,
  ) async {
    final name = await askForText(
      context,
      title: 'Rename Tournament',
      initialValue: tournament.name,
    );
    if (name != null && name.isNotEmpty) {
      await ref
          .read(tournamentsProvider.notifier)
          .renameTournament(tournament, name);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Tournament tournament,
  ) async {
    final confirmed = await confirmDialog(
      context,
      message: 'Delete ${tournament.name}?',
    );
    if (confirmed) {
      await ref
          .read(tournamentsProvider.notifier)
          .deleteTournament(tournament.id!);
    }
  }
}
