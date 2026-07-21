import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database_helper.dart';
import '../models/player.dart';
import '../models/tournament.dart';
import '../providers/players_provider.dart';
import '../providers/tournament_detail_providers.dart';
import '../providers/tournaments_provider.dart';
import '../widgets/dialogs.dart';
import 'rankings_screen.dart';

// Shows one tournament: the players in it, and buttons to add players,
// play the tournament (generate random matches) and view the rankings.
class TournamentDetailScreen extends ConsumerWidget {
  final Tournament tournament;

  const TournamentDetailScreen({super.key, required this.tournament});

  int get _tournamentId => tournament.id!;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersValue = ref.watch(tournamentPlayersProvider(_tournamentId));

    return Scaffold(
      appBar: AppBar(title: Text(tournament.name)),
      body: playersValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (players) => _buildBody(context, ref, players),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPlayer(context, ref),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Player'),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<Player> players,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: players.length < 2
                      ? null
                      : () => _playTournament(context, ref),
                  icon: const Icon(Icons.casino),
                  label: const Text('Play Tournament'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            RankingsScreen(tournament: tournament),
                      ),
                    );
                  },
                  icon: const Icon(Icons.leaderboard),
                  label: const Text('Rankings'),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: players.isEmpty
              ? const Center(
                  child: Text('No players added yet. Use the button below.'),
                )
              : ListView.builder(
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final player = players[index];
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(player.name),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _removePlayer(ref, player),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // Add a player who is not already in this tournament.
  Future<void> _addPlayer(BuildContext context, WidgetRef ref) async {
    final allPlayers = await ref.read(playersProvider.future);
    final currentPlayers =
        await ref.read(tournamentPlayersProvider(_tournamentId).future);
    final currentIds = currentPlayers.map((p) => p.id).toSet();

    final available =
        allPlayers.where((p) => !currentIds.contains(p.id)).toList();

    if (!context.mounted) return;

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All players are already added. Create more players.'),
        ),
      );
      return;
    }

    final chosen = await showDialog<Player>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Choose a player'),
          children: available.map((player) {
            return SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(player),
              child: Text(player.name),
            );
          }).toList(),
        );
      },
    );

    if (chosen != null) {
      await DatabaseHelper.instance
          .addPlayerToTournament(_tournamentId, chosen.id!);
      ref.invalidate(tournamentPlayersProvider(_tournamentId));
    }
  }

  Future<void> _removePlayer(WidgetRef ref, Player player) async {
    await DatabaseHelper.instance
        .removePlayerFromTournament(_tournamentId, player.id!);
    ref.invalidate(tournamentPlayersProvider(_tournamentId));
  }

  // Generate the random matches and pick random winners, then refresh the
  // matches, rankings and tournament status.
  Future<void> _playTournament(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDialog(
      context,
      message: 'This will pair the players randomly and pick random winners. '
          'Any previous results will be replaced. Continue?',
    );
    if (!confirmed) return;

    await DatabaseHelper.instance.generateRandomMatches(_tournamentId);

    ref.invalidate(tournamentMatchesProvider(_tournamentId));
    ref.invalidate(tournamentRankingsProvider(_tournamentId));
    await ref.read(tournamentsProvider.notifier).refresh();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Matches played. Open Rankings to see the results.')),
    );
  }
}
