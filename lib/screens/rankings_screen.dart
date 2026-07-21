import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player_ranking.dart';
import '../models/tournament.dart';
import '../providers/tournament_detail_providers.dart';

// Shows the final rankings for a tournament: players ordered by wins, with
// the top three places clearly marked. Also lists the matches that were
// played.
class RankingsScreen extends ConsumerWidget {
  final Tournament tournament;

  const RankingsScreen({super.key, required this.tournament});

  int get _tournamentId => tournament.id!;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rankingsValue = ref.watch(tournamentRankingsProvider(_tournamentId));
    final matchesValue = ref.watch(tournamentMatchesProvider(_tournamentId));

    return Scaffold(
      appBar: AppBar(title: Text('${tournament.name} - Rankings')),
      body: rankingsValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (rankings) {
          final matchesPlayed = matchesValue.maybeWhen(
            data: (matches) => matches.isNotEmpty,
            orElse: () => false,
          );

          if (!matchesPlayed) {
            return const Center(
              child: Text(
                'No matches played yet.\nGo back and press "Play Tournament".',
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            itemCount: rankings.length,
            itemBuilder: (context, index) {
              final ranking = rankings[index];
              final place = index + 1;
              return _RankingTile(place: place, ranking: ranking);
            },
          );
        },
      ),
    );
  }
}

class _RankingTile extends StatelessWidget {
  final int place;
  final PlayerRanking ranking;

  const _RankingTile({required this.place, required this.ranking});

  // A short label for the top three places, otherwise just the number.
  String get _placeLabel {
    switch (place) {
      case 1:
        return '1st';
      case 2:
        return '2nd';
      case 3:
        return '3rd';
      default:
        return '${place}th';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTopThree = place <= 3;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: isTopThree
          ? Theme.of(context).colorScheme.secondaryContainer
          : null,
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            '$place',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          ranking.playerName,
          style: TextStyle(
            fontWeight: isTopThree ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text('$_placeLabel place'),
        trailing: Text(
          '${ranking.wins} wins',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
