import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/player_controller.dart';
import 'add_edit_player_screen.dart';

class PlayerListScreen extends ConsumerWidget {
  const PlayerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the player list state from Riverpod
    final playerState = ref.watch(playerControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Players'),
      ),
      body: playerState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading players: $err')),
        data: (players) {
          if (players.isEmpty) {
            return Center(
              child: Text(
                'No players registered yet.',
                style: TextStyle(fontSize: 16.sp, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final player = players[index];
              
              // Swipe to Delete wrap
              return Dismissible(
                key: Key(player.id.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  if (player.id != null) {
                    ref.read(playerControllerProvider.notifier).removePlayer(player.id!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${player.name} removed.')),
                    );
                  }
                },
                child: Card(
                  margin: EdgeInsets.only(bottom: 10.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                    leading: CircleAvatar(
                      radius: 20.r,
                      child: const Icon(Icons.person),
                    ),
                    title: Text(
                      player.name,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Rating: ${player.rating}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.deepPurple),
                      onPressed: () {
                        // Open the Edit Screen setup
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddEditPlayerScreen(player: player),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Open the Create Screen setup
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditPlayerScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}