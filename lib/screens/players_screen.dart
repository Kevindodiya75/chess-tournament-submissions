import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/player.dart';
import '../providers/providers.dart';
import '../widgets/app_scaffold.dart';

class PlayersScreen extends ConsumerWidget {
  final ValueChanged<int> onNavigation;
  const PlayersScreen({super.key, required this.onNavigation});

  Future<void> _form(BuildContext context, WidgetRef ref, {Player? player}) async {
    final name = TextEditingController(text: player?.name);
    final email = TextEditingController(text: player?.email);
    final rating = TextEditingController(text: '${player?.rating ?? 1000}');
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: Text(player == null ? 'Add Player' : 'Edit Player'),
      content: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
        TextFormField(controller: email, decoration: const InputDecoration(labelText: 'Email'), validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
        TextFormField(controller: rating, decoration: const InputDecoration(labelText: 'Rating'), keyboardType: TextInputType.number),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), ElevatedButton(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(context, true); }, child: const Text('Save'))],
    ));
    if (ok != true) return;
    final db = ref.read(databaseProvider);
    try {
      if (player == null) {
        await db.insert('players', {'name': name.text.trim(), 'email': email.text.trim(), 'rating': int.tryParse(rating.text) ?? 1000});
      } else {
        await db.update('players', {'name': name.text.trim(), 'email': email.text.trim(), 'rating': int.tryParse(rating.text) ?? player.rating}, where: 'id = ?', whereArgs: [player.id]);
      }
      ref.invalidate(playersProvider);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save player: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playersProvider);
    return AppScaffold(title: 'Players', selectedIndex: 0, onNavigation: onNavigation, floatingActionButton: FloatingActionButton.extended(onPressed: () => _form(context, ref), icon: const Icon(Icons.person_add), label: const Text('Add Player')), body: players.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (items) => items.isEmpty ? const Center(child: Text('No players yet. Add your first player.')) : ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(height: 8), itemBuilder: (_, i) {
        final p = items[i];
        return Card(child: ListTile(leading: CircleAvatar(child: Text(p.name.isEmpty ? '?' : p.name[0].toUpperCase())), title: Text(p.name), subtitle: Text('${p.email}\nRating: ${p.rating}'), isThreeLine: true, trailing: PopupMenuButton<String>(onSelected: (v) async { if (v == 'edit') await _form(context, ref, player: p); else { await ref.read(databaseProvider).delete('players', where: 'id = ?', whereArgs: [p.id]); ref.invalidate(playersProvider); } }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))])));
      }),
    ));
  }
}
