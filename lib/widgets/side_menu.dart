import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';

class SideMenu extends StatelessWidget {
  const SideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue,
            ),
            child: Center(
              child: Text(
                "Chess Tournament",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () {
              context.push(AppRoutes.home);
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text("Players"),
            onTap: () {
              Navigator.pop(context); // Closes drawer safely
              context.push(AppRoutes.playerList); // Lateral move
            },
          ),
          ListTile(
            leading: const Icon(Icons.emoji_events),
            title: const Text("Tournaments"),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.tournamentList);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sports_esports),
            title: const Text("Generate Matches"),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.generateMatch);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("Match History"),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.matchHistory);
            },
          ),
          ListTile(
            leading: const Icon(Icons.leaderboard),
            title: const Text("Rankings"),
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.ranking);
            },
          ),
        ],
      ),
    );
  }
}