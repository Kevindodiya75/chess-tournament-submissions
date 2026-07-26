import 'package:flutter/material.dart';
import 'package:chess_tournament/widgets/dashboard_card.dart';
import 'player_screen.dart';
import 'tournament_screen.dart';
import '../providers/theme_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;
    double aspectRatio = 0.75;

    if (width >= 1200) {
      crossAxisCount = 4;
      aspectRatio = 1.35;
    } else if (width >= 700) {
      crossAxisCount = 2;
      aspectRatio = 1.0;
    } else {
      crossAxisCount = 2;
      aspectRatio = 0.75;
    }
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(140),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF0F172A), Color(0xFF1E3A8A)]
                  : const [Color(0xff2563EB), Color(0xff3B82F6)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "♟ Chess Tournament",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      IconButton(
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                            ref.watch(themeProvider) == ThemeMode.dark
                                ? Icons.light_mode
                                : Icons.dark_mode,
                            key: ValueKey(ref.watch(themeProvider)),
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () {
                          ref.read(themeProvider.notifier).toggleTheme();
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Manage tournaments professionally",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: aspectRatio,
                    children: [
                      dashboard.when(
                        data: (stats) => DashboardCard(
                          icon: Icons.people,
                          title: "Players",
                          value: stats.totalPlayers.toString(),
                          color: Colors.blue,
                        ),
                        loading: () => const DashboardCard(
                          icon: Icons.people,
                          title: "Players",
                          value: "...",
                          color: Colors.blue,
                        ),
                        error: (_, __) => const DashboardCard(
                          icon: Icons.people,
                          title: "Players",
                          value: "0",
                          color: Colors.blue,
                        ),
                      ),

                      dashboard.when(
                        data: (stats) => DashboardCard(
                          icon: Icons.emoji_events,
                          title: "Tournaments",
                          value: stats.totalTournaments.toString(),
                          color: Colors.orange,
                        ),
                        loading: () => const DashboardCard(
                          icon: Icons.emoji_events,
                          title: "Tournaments",
                          value: "...",
                          color: Colors.orange,
                        ),
                        error: (_, __) => const DashboardCard(
                          icon: Icons.emoji_events,
                          title: "Tournaments",
                          value: "0",
                          color: Colors.orange,
                        ),
                      ),

                      dashboard.when(
                        data: (stats) => DashboardCard(
                          icon: Icons.sports,
                          title: "Matches",
                          value: stats.totalMatches.toString(),
                          color: Colors.green,
                        ),
                        loading: () => const DashboardCard(
                          icon: Icons.sports,
                          title: "Matches",
                          value: "...",
                          color: Colors.green,
                        ),
                        error: (_, __) => const DashboardCard(
                          icon: Icons.sports,
                          title: "Matches",
                          value: "0",
                          color: Colors.green,
                        ),
                      ),

                      dashboard.when(
                        data: (stats) => DashboardCard(
                          icon: Icons.schedule,
                          title: "Pending",
                          value: stats.pendingMatches.toString(),
                          color: Colors.red,
                        ),
                        loading: () => const DashboardCard(
                          icon: Icons.schedule,
                          title: "Pending",
                          value: "...",
                          color: Colors.red,
                        ),
                        error: (_, __) => const DashboardCard(
                          icon: Icons.schedule,
                          title: "Pending",
                          value: "0",
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: width > 700 ? 350 : double.infinity,
                    
                    child: FilledButton.icon(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PlayerScreen(),
                          ),
                        );

                        ref.invalidate(dashboardProvider);
                      },
                      icon: const Icon(Icons.people),
                      label: const Text("Manage Players"),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: width > 700 ? 350 : double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TournamentScreen(),
                          ),
                        );

                        ref.invalidate(dashboardProvider);
                      },
                      icon: const Icon(Icons.emoji_events),
                      label: const Text("Manage Tournaments"),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    "Built with Flutter ♟",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
