import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tournament.dart';
import '../models/player.dart';
import '../providers/providers.dart';

class TournamentDetailScreen extends ConsumerWidget {
  final Tournament tournament;
  const TournamentDetailScreen({super.key, required this.tournament});

  Future<void> _addPlayer(BuildContext context, WidgetRef ref, List<Player> current) async {
    final all = await ref.read(playersProvider.future);
    final available = all.where((p) => !current.any((x) => x.id == p.id)).toList();
    if (available.isEmpty) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All players are already added.'))); return; }
    Player? selected = available.first;
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Add Player'), content: DropdownButtonFormField<Player>(value: selected, items: available.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(), onChanged: (v) => selected = v), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add'))]));
    if (ok == true && selected != null) { await ref.read(databaseProvider).addPlayerToTournament(tournament.id!, selected!.id!); ref.invalidate(tournamentPlayersProvider(tournament.id!)); }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(tournamentPlayersProvider(tournament.id!));
    final matches = ref.watch(matchesProvider(tournament.id!));
    final rankings = ref.watch(rankingsProvider(tournament.id!));
    return Scaffold(appBar: AppBar(title: Text(tournament.name)), body: RefreshIndicator(onRefresh: () async { ref.invalidate(tournamentPlayersProvider(tournament.id!)); ref.invalidate(matchesProvider(tournament.id!)); ref.invalidate(rankingsProvider(tournament.id!)); await ref.read(tournamentPlayersProvider(tournament.id!).future); }, child: ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [const Icon(Icons.place), const SizedBox(width: 10), Expanded(child: Text('${tournament.location}\n${tournament.date}', style: Theme.of(context).textTheme.titleMedium)), ElevatedButton.icon(onPressed: () => _addPlayer(context, ref, players.value ?? const []), icon: const Icon(Icons.person_add), label: const Text('Add'))]))),
      const SizedBox(height: 12),
      Text('Players (${players.value?.length ?? 0})', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 6),
      players.when(loading: () => const LinearProgressIndicator(), error: (e, _) => Text('$e'), data: (items) => items.isEmpty ? const Padding(padding: EdgeInsets.all(16), child: Text('Add players to begin.')) : Wrap(spacing: 8, runSpacing: 8, children: items.map((p) => Chip(label: Text(p.name), onDeleted: () async { await ref.read(databaseProvider).removePlayerFromTournament(tournament.id!, p.id!); ref.invalidate(tournamentPlayersProvider(tournament.id!)); })).toList())),
      const SizedBox(height: 20),
      SizedBox(height: 48, child: ElevatedButton.icon(onPressed: () async { try { await ref.read(tournamentServiceProvider).runRandomRound(tournament.id!); ref.invalidate(matchesProvider(tournament.id!)); ref.invalidate(rankingsProvider(tournament.id!)); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Random round completed.'))); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); } }, icon: const Icon(Icons.shuffle), label: const Text('RUN RANDOM ROUND'))),
      const SizedBox(height: 20),
      Text('Final Rankings', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      rankings.when(loading: () => const LinearProgressIndicator(), error: (e, _) => Text('$e'), data: (rows) => Column(children: [for (var i = 0; i < rows.length && i < 3; i++) Card(child: ListTile(leading: CircleAvatar(child: Text('${i + 1}')), title: Text(rows[i]['name'] as String), subtitle: Text('${rows[i]['wins']} wins • Rating ${rows[i]['rating']}'), trailing: i == 0 ? const Icon(Icons.emoji_events) : null))])),
      const SizedBox(height: 20),
      Text('Match History', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      matches.when(loading: () => const LinearProgressIndicator(), error: (e, _) => Text('$e'), data: (items) => FutureBuilder<List<Player>>(future: ref.read(playersProvider.future), builder: (_, snap) { final map = {for (final p in snap.data ?? <Player>[]) p.id!: p.name}; return items.isEmpty ? const Text('No matches played yet.') : Column(children: items.map((m) => Card(child: ListTile(leading: CircleAvatar(child: Text('${m.round}')), title: Text('${map[m.player1Id] ?? 'Player'} vs ${map[m.player2Id] ?? 'Player'}'), subtitle: Text('Winner: ${map[m.winnerId] ?? 'Player'}'), trailing: Text('R${m.round}')))).toList()); })),
    ])));
  }
}
