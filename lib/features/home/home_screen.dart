import 'dart:io'; // Necessary for exiting the application on Windows
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/custom_appbar.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/side_menu.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: const CustomAppBar(
      //   title: AppStrings.appName,
      //   showBackButton: false, // Ensures the hamburger menu is visible
      // ),
      appBar: AppBar(
  title: const Text(AppStrings.appName),
),
      drawer: const SideMenu(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            DashboardCard(
              title: "Players",
              icon: Icons.people,
              onTap: () => context.push(AppRoutes.playerList),
            ),
            DashboardCard(
              title: "Tournaments",
              icon: Icons.emoji_events,
              onTap: () => context.push(AppRoutes.tournamentList),
            ),
            DashboardCard(
              title: "Generate Matches",
              icon: Icons.sports_esports,
              onTap: () => context.push(AppRoutes.generateMatch),
            ),
            DashboardCard(
              title: "Match History",
              icon: Icons.history,
              onTap: () => context.push(AppRoutes.matchHistory),
            ),
            DashboardCard(
              title: "Rankings",
              icon: Icons.leaderboard,
              onTap: () => context.push(AppRoutes.ranking),
            ),
            DashboardCard(
              title: "Exit",
              icon: Icons.exit_to_app,
              onTap: () {
                // Completely prevents "popped the last page off of the stack" error
                exit(0); 
              },
            ),
          ],
        ),
      ),
    );
  }
}