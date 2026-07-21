import 'package:flutter/material.dart';

import 'players_screen.dart';
import 'tournaments_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text("Chess Tournament Manager"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [

            dashboardCard(
              context,
              Icons.people,
              "Players",
              Colors.blue,
              const PlayersScreen(),
            ),

            dashboardCard(
              context,
              Icons.emoji_events,
              "Tournaments",
              Colors.orange,
              const TournamentsScreen(),
            ),

          ],
        ),
      ),
    );
  }

  Widget dashboardCard(
      BuildContext context,
      IconData icon,
      String title,
      Color color,
      Widget page,
      ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            CircleAvatar(
              radius: 35,
              backgroundColor: color.withOpacity(.15),
              child: Icon(
                icon,
                size: 40,
                color: color,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

          ],
        ),
      ),
    );
  }
}