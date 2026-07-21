import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../providers/player_provider.dart';

class AddPlayerScreen extends ConsumerStatefulWidget {
  final Player? player;

  const AddPlayerScreen({
    super.key,
    this.player,
  });

  @override
  ConsumerState<AddPlayerScreen> createState() => _AddPlayerScreenState();
}
class _AddPlayerScreenState extends ConsumerState<AddPlayerScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final ratingController = TextEditingController();
  final countryController = TextEditingController();
  @override
  void initState() {
    super.initState();

    if (widget.player != null) {
      nameController.text = widget.player!.name;
      ageController.text = widget.player!.age.toString();
      ratingController.text = widget.player!.rating.toString();
      countryController.text = widget.player!.country;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Player"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Player Name",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Age",
                prefixIcon: Icon(Icons.cake),
                border: OutlineInputBorder(),
              ),
            ),
            TextField(
              controller: ratingController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Rating",
                prefixIcon: Icon(Icons.star),
                border: OutlineInputBorder(),
              ),
            ),
            TextField(
              controller: countryController,
              decoration: const InputDecoration(
                labelText: "Country",
                prefixIcon: Icon(Icons.public),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty ||
                    ageController.text.trim().isEmpty ||
                    ratingController.text.trim().isEmpty ||
                    countryController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please fill all fields"),
                    ),
                  );
                  return;
                }
                final player = Player(
                  id: widget.player?.id,
                  name: nameController.text,
                  age: int.parse(ageController.text),
                  rating: int.parse(ratingController.text),
                  country: countryController.text,
                );

                if (widget.player == null) {
                  await ref.read(playerProvider.notifier).addPlayer(player);
                } else {
                  await ref.read(playerProvider.notifier).updatePlayer(player);
                }

                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(
                widget.player == null ? "Save Player" : "Update Player",
              ),
            ),          ],
        ),
      ),
    );
  }
}