import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_routes.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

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
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () => context.go(AppRoutes.home),
          ),

          ListTile(
            leading: const Icon(Icons.people),
            title: const Text("Players"),
            onTap: () => context.go(AppRoutes.playerList),
          ),

          ListTile(
            leading: const Icon(Icons.emoji_events),
            title: const Text("Tournaments"),
            onTap: () => context.go(AppRoutes.tournamentList),
          ),

          ListTile(
            leading: const Icon(Icons.shuffle),
            title: const Text("Generate Matches"),
            onTap: () => context.go(AppRoutes.generateMatch),
          ),

          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("Match History"),
            onTap: () => context.go(AppRoutes.matchHistory),
          ),

          ListTile(
            leading: const Icon(Icons.leaderboard),
            title: const Text("Rankings"),
            onTap: () => context.go(AppRoutes.ranking),
          ),
        ],
      ),
    );
  }
}