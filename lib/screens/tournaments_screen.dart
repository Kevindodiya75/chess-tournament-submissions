import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/providers.dart';
import '../widgets/app_scaffold.dart';
import 'tournament_detail_screen.dart';

class TournamentsScreen extends ConsumerWidget {
  final ValueChanged<int> onNavigation;

  const TournamentsScreen({
    super.key,
    required this.onNavigation,
  });

  Future<void> _form(
    BuildContext context,
    WidgetRef ref, {
    Tournament? tournament,
  }) async {
    final name = TextEditingController(text: tournament?.name);
    final location = TextEditingController(text: tournament?.location);
    final date = TextEditingController(
      text: tournament?.date ??
          DateTime.now().toIso8601String().substring(0, 10),
    );

    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          tournament == null
              ? 'Create Tournament'
              : 'Edit Tournament',
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Tournament name',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: location,
                decoration: const InputDecoration(
                  labelText: 'Location',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: date,
                decoration: const InputDecoration(
                  labelText: 'Date (YYYY-MM-DD)',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final db = ref.read(databaseProvider);

    if (tournament == null) {
      await db.insert(
        'tournaments',
        {
          'name': name.text.trim(),
          'location': location.text.trim(),
          'date': date.text.trim(),
          'status': 'upcoming',
        },
      );
    } else {
      await db.update(
        'tournaments',
        {
          'name': name.text.trim(),
          'location': location.text.trim(),
          'date': date.text.trim(),
        },
        where: 'id = ?',
        whereArgs: [tournament.id],
      );
    }

    ref.invalidate(tournamentsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournaments = ref.watch(tournamentsProvider);

    return AppScaffold(
      title: 'Tournaments',
      selectedIndex: 1,
      onNavigation: onNavigation,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Create'),
      ),
      body: tournaments.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e'),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No tournaments yet.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final t = items[i];

              return Card(
                child: ListTile(
                  isThreeLine: true,
                  leading: const CircleAvatar(
                    child: Icon(Icons.emoji_events),
                  ),
                  title: Text(t.name),
                  subtitle: Text(
                    '${t.location}\n'
                    '${t.date} • ${t.status.toUpperCase()}',
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TournamentDetailScreen(
                          tournament: t,
                        ),
                      ),
                    );
                  },
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'edit') {
                        await _form(
                          context,
                          ref,
                          tournament: t,
                        );
                      } else {
                        await ref
                            .read(databaseProvider)
                            .delete(
                              'tournaments',
                              where: 'id = ?',
                              whereArgs: [t.id],
                            );

                        ref.invalidate(tournamentsProvider);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}