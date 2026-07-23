import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/tournament.dart';
import '../../providers/tournament_provider.dart';
import '../../theme/app_theme.dart';
import 'add_edit_tournament_dialog.dart';
import 'tournament_detail_screen.dart';

class TournamentsListScreen extends ConsumerStatefulWidget {
  const TournamentsListScreen({super.key});

  @override
  ConsumerState<TournamentsListScreen> createState() => _TournamentsListScreenState();
}

class _TournamentsListScreenState extends ConsumerState<TournamentsListScreen> {
  bool _showArchived = false;

  void _switchTab(bool archived) {
    setState(() => _showArchived = archived);
    ref.read(tournamentListProvider.notifier).loadTournaments(archived: archived);
  }

  @override
  Widget build(BuildContext context) {
    final tournaments = ref.watch(tournamentListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chess Tournament Manager')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _TabChip(
                    label: 'Recent',
                    selected: !_showArchived,
                    onTap: () => _switchTab(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TabChip(
                    label: 'Archived',
                    selected: _showArchived,
                    onTap: () => _switchTab(true),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: tournaments.isEmpty
                ? _EmptyState(showArchived: _showArchived)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: tournaments.length,
                    itemBuilder: (context, index) => _TournamentCard(tournament: tournaments[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const AddEditTournamentDialog(),
        ),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New tournament', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: selected ? null : Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool showArchived;
  const _EmptyState({required this.showArchived});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_outlined, size: 96, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              showArchived
                  ? 'No archived tournaments yet.'
                  : 'No tournaments yet. Create your first tournament to get started.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _TournamentCard extends ConsumerWidget {
  final Tournament tournament;
  const _TournamentCard({required this.tournament});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          // ignore: deprecated_member_use
          backgroundColor: AppColors.primary.withOpacity(0.15),
          child: const Icon(Icons.emoji_events, color: AppColors.primary),
        ),
        title: Text(tournament.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(tournament.createdDate),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            final notifier = ref.read(tournamentListProvider.notifier);
            if (value == 'archive') {
              await notifier.archiveTournament(tournament, !tournament.isArchived);
            } else if (value == 'delete') {
              await notifier.deleteTournament(tournament.id!);
            } else if (value == 'edit') {
              showDialog(
                context: context,
                builder: (_) => AddEditTournamentDialog(tournament: tournament),
              );
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Rename')),
            PopupMenuItem(
              value: 'archive',
              child: Text(tournament.isArchived ? 'Unarchive' : 'Archive'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TournamentDetailScreen(tournament: tournament)),
          );
        },
      ),
    );
  }
}
