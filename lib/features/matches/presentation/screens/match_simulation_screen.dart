import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/match_controller.dart';

class MatchSimulationScreen extends ConsumerWidget {
  final int tournamentId;

  const MatchSimulationScreen({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchState = ref.watch(matchControllerProvider(tournamentId));
    final standingsState = ref.watch(standingsProvider(tournamentId));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Match Arena & Rankings'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.sports_soccer), text: 'Fixtures'),
              Tab(icon: Icon(Icons.emoji_events), text: 'Standings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Match Generation and Simulation View
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => ref.read(matchControllerProvider(tournamentId).notifier).pairPlayers(),
                          child: const Text('Random Pairings'),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple.shade50),
                          onPressed: () => ref.read(matchControllerProvider(tournamentId).notifier).runSimulation(),
                          child: const Text('Simulate Matches'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: matchState.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(child: Text('Error: $err')),
                      data: (matches) {
                        if (matches.isEmpty) {
                          return const Center(child: Text('Tap "Random Pairings" to build fixtures.'));
                        }
                        return ListView.builder(
                          itemCount: matches.length,
                          itemBuilder: (context, index) {
                            final match = matches[index];
                            return Card(
                              margin: EdgeInsets.only(bottom: 8.h),
                              child: Padding(
                                padding: EdgeInsets.all(12.w),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        match.player1Name,
                                        style: TextStyle(
                                          fontWeight: match.winnerId == match.player1Id ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                    Text('vs', style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                                    Expanded(
                                      child: Text(
                                        match.player2Name,
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          fontWeight: match.winnerId == match.player2Id ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Icon(
                                      match.isPlayed ? Icons.check_circle : Icons.radio_button_off,
                                      color: match.isPlayed ? Colors.green : Colors.grey,
                                      size: 18.r,
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
            
            // Tab 2: Leaderboard and 1st, 2nd, 3rd Podium Ranking System View
            standingsState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error computing stats: $err')),
              data: (standings) {
                if (standings.isEmpty) {
                  return const Center(child: Text('No rank data available yet.'));
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: standings.length,
                  itemBuilder: (context, index) {
                    final row = standings[index];
                    
                    // Identify 1st, 2nd, 3rd rankings
                    Widget? leadingIcon;
                    if (index == 0) leadingIcon = const Icon(Icons.looks_one, color: Colors.amber);
                    if (index == 1) leadingIcon = const Icon(Icons.looks_two, color: Colors.grey);
                    if (index == 2) leadingIcon = const Icon(Icons.looks_3, color: Colors.brown);

                    return Card(
                      color: index < 3 ? Colors.amber.shade50 : null,
                      child: ListTile(
                        leading: leadingIcon ?? CircleAvatar(radius: 14.r, child: Text('${index + 1}')),
                        title: Text(row['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Performance Rating: ${row['rating']}'),
                        trailing: Text('${row['score']} Pts', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                );
              },
            )
          ],
        ),
      ),
    );
  }
}