import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/tournament.dart';
import '../../models/tournament_player.dart';
import '../../models/match_model.dart';
import '../../providers/player_provider.dart';
import '../../providers/tournament_detail_provider.dart';
import '../../theme/app_theme.dart';

class TournamentDetailScreen extends ConsumerWidget {
  final Tournament tournament;
  const TournamentDetailScreen({super.key, required this.tournament});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailState = ref.watch(tournamentDetailProvider(tournament.id!));
    final notifier = ref.read(tournamentDetailProvider(tournament.id!).notifier);

    // group matches by round number, newest round first
    final matchesByRound = <int, List<MatchModel>>{};
    for (final match in detailState.matches) {
      matchesByRound.putIfAbsent(match.round, () => []).add(match);
    }
    final sortedRounds = matchesByRound.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: Text(tournament.name)),
      body: detailState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: notifier.loadAll,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _SectionHeader(
                    title: 'Players (${detailState.players.length})',
                    actionLabel: 'Add player',
                    onAction: () => _showAddPlayerSheet(context, tournament.id!),
                  ),
                  const SizedBox(height: 8),
                  if (detailState.players.isEmpty)
                    const _EmptyHint(
                        text: 'No players added yet. Add players to start the tournament.')
                  else
                    ...detailState.players.map((tp) => _PlayerTile(
                          tournamentPlayer: tp,
                          onRemove: () => notifier.removePlayer(tp.playerId),
                        )),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed:
                        detailState.players.length < 2 ? null : () => notifier.generateRandomRound(),
                    icon: const Icon(Icons.casino_outlined),
                    label: const Text('Generate random round'),
                  ),
                  const SizedBox(height: 24),
                  if (sortedRounds.isNotEmpty) ...[
                    const Text('Matches', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...sortedRounds.map((round) => _RoundSection(
                          round: round,
                          matches: matchesByRound[round]!,
                          players: detailState.players,
                        )),
                    const SizedBox(height: 8),
                    const Text('Final rankings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _RankingsPodium(rankings: notifier.rankings),
                  ],
                ],
              ),
            ),
    );
  }

  void _showAddPlayerSheet(BuildContext context, int tournamentId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _AddExistingPlayerSheet(tournamentId: tournamentId),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({required this.title, required this.actionLabel, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        TextButton.icon(
          onPressed: onAction,
          icon: const Icon(Icons.add),
          label: Text(actionLabel),
        ),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Text(text, style: const TextStyle(color: Colors.grey)),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  final TournamentPlayer tournamentPlayer;
  final VoidCallback onRemove;

  const _PlayerTile({required this.tournamentPlayer, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          // ignore: deprecated_member_use
          backgroundColor: AppColors.primary.withOpacity(0.15),
          child: Text(
            tournamentPlayer.player!.name.isNotEmpty
                ? tournamentPlayer.player!.name[0].toUpperCase()
                : '?',
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(tournamentPlayer.player!.name),
        subtitle: Text(
            'Elo ${tournamentPlayer.player!.elo} • ${tournamentPlayer.wins}W / ${tournamentPlayer.losses}L'),
        trailing: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: onRemove,
        ),
      ),
    );
  }
}

class _RoundSection extends StatelessWidget {
  final int round;
  final List<MatchModel> matches;
  final List<TournamentPlayer> players;

  const _RoundSection({required this.round, required this.matches, required this.players});

  String _nameFor(int? playerId) {
    if (playerId == null) return 'Bye';
    final found = players.where((p) => p.playerId == playerId);
    return found.isEmpty ? 'Unknown' : found.first.player!.name;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Round $round',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 6),
          ...matches.map((match) {
            final p1Name = _nameFor(match.player1Id);
            final p2Name = match.player2Id == null ? null : _nameFor(match.player2Id);
            final winnerName = _nameFor(match.winnerId);

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.sports_esports_outlined, color: AppColors.primary),
                title: Text(p2Name == null ? '$p1Name (bye)' : '$p1Name vs $p2Name'),
                subtitle: Text('Winner: $winnerName'),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _RankingsPodium extends StatelessWidget {
  final List<TournamentPlayer> rankings;
  const _RankingsPodium({required this.rankings});

  @override
  Widget build(BuildContext context) {
    final top3 = rankings.take(3).toList();
    if (top3.isEmpty) return const SizedBox.shrink();

    const medals = ['🥇', '🥈', '🥉'];
    const labels = ['1st place', '2nd place', '3rd place'];

    return Column(
      children: List.generate(top3.length, (index) {
        final tp = top3[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Text(medals[index], style: const TextStyle(fontSize: 24)),
            title: Text(tp.player!.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${labels[index]} • ${tp.points} pts • ${tp.wins}W / ${tp.losses}L'),
          ),
        );
      }),
    );
  }
}

/// Bottom sheet used to add EXISTING saved players (from the Players tab)
/// into this tournament. Checking a box = join tournament.
class _AddExistingPlayerSheet extends ConsumerWidget {
  final int tournamentId;
  const _AddExistingPlayerSheet({required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allPlayers = ref.watch(playerListProvider);
    final detailState = ref.watch(tournamentDetailProvider(tournamentId));
    final addedIds = detailState.players.map((p) => p.playerId).toSet();
    final notifier = ref.read(tournamentDetailProvider(tournamentId).notifier);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add players to tournament',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (allPlayers.isEmpty)
            const Text('No saved players yet. Add players first from the Players tab.',
                style: TextStyle(color: Colors.grey))
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: allPlayers.length,
                itemBuilder: (context, index) {
                  final player = allPlayers[index];
                  final isAdded = addedIds.contains(player.id);
                  return CheckboxListTile(
                    value: isAdded,
                    title: Text(player.name),
                    subtitle: Text('Elo ${player.elo}'),
                    onChanged: (checked) {
                      if (checked == true) {
                        notifier.addPlayer(player.id!);
                      } else {
                        notifier.removePlayer(player.id!);
                      }
                    },
                  );
                },
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}
