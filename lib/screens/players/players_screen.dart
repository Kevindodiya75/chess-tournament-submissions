import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/player.dart';
import '../../providers/player_provider.dart';
import '../../theme/app_theme.dart';
import 'add_edit_player_sheet.dart';

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  int _tabIndex = 0;
  final _tabs = const ['Players', 'Teams', 'Lists'];

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playerListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Players and teams')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '${players.length} saved players',
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: List.generate(_tabs.length, (index) {
                final selected = _tabIndex == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tabIndex = index),
                    child: Container(
                      margin: EdgeInsets.only(right: index != _tabs.length - 1 ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: selected ? null : Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        _tabs[index],
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _tabIndex == 0
                ? _PlayersList(players: players)
                : Center(
                    child: Text(
                      _tabIndex == 1 ? 'Teams coming soon' : 'Lists coming soon',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
          ),
        ],
      ),
      // Add Player screen stays INSIDE this Players & Teams screen,
      // opened as a bottom sheet (no separate route/page).
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => const AddEditPlayerSheet(),
              ),
              child: const Icon(Icons.person_add, color: Colors.white),
            )
          : null,
    );
  }
}

class _PlayersList extends ConsumerWidget {
  final List<Player> players;
  const _PlayersList({required this.players});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (players.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'No players available. Add new players to include them in the tournaments.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
      itemCount: players.length,
      itemBuilder: (context, index) {
        final player = players[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              // ignore: deprecated_member_use
              backgroundColor: AppColors.primary.withOpacity(0.15),
              child: Text(
                player.name.isNotEmpty ? player.name[0].toUpperCase() : '?',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(player.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Elo ${player.elo}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (_) => AddEditPlayerSheet(player: player),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete player'),
                        content: Text('Remove ${player.name}? This cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      ref.read(playerListProvider.notifier).deletePlayer(player.id!);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
