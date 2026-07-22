import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../models/player.dart';
import '../../../providers/player_provider.dart';

class PlayerDetailsScreen extends ConsumerWidget {
  final Player player;

  const PlayerDetailsScreen({
    super.key,
    required this.player,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Player Details",
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            const SizedBox(height: 10),

            const CircleAvatar(
              radius: 55,
              child: Icon(
                Icons.person,
                size: 60,
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                player.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 30),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  children: [

                    _buildInfoRow(
                      Icons.badge,
                      "Player ID",
                      "${player.id}",
                    ),

                    const Divider(),

                    _buildInfoRow(
                      Icons.person,
                      "Name",
                      player.name,
                    ),

                    const Divider(),

                    _buildInfoRow(
                      Icons.cake,
                      "Age",
                      "${player.age}",
                    ),

                    const Divider(),

                    _buildInfoRow(
                      Icons.star,
                      "Rating",
                      "${player.rating}",
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 35),

            ElevatedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text("Edit Player"),
              onPressed: () {
                context.push(
                  AppRoutes.editPlayer,
                  extra: player,
                );
              },
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.delete),
              label: const Text("Delete Player"),
              onPressed: () async {
                final confirm = await ConfirmationDialog.show(
                  context: context,
                  title: "Delete Player",
                  message:
                      "Are you sure you want to delete ${player.name}?",
                );

                if (confirm != true) return;

                await ref
                    .read(playerProvider.notifier)
                    .deletePlayer(player.id!);

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Player deleted successfully",
                    ),
                  ),
                );

                context.go(AppRoutes.playerList);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [

        Icon(icon),

        const SizedBox(width: 15),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
            ),
          ),
        ),

        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}