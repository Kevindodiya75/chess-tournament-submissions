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
  ConsumerState<AddPlayerScreen> createState() =>
      _AddPlayerScreenState();
}

class _AddPlayerScreenState
    extends ConsumerState<AddPlayerScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController ageController;
  late TextEditingController countryController;
  late TextEditingController ratingController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.player?.name ?? "",
    );

    ageController = TextEditingController(
      text: widget.player?.age.toString() ?? "",
    );

    countryController = TextEditingController(
      text: widget.player?.country ?? "",
    );

    ratingController = TextEditingController(
      text: widget.player?.rating.toString() ?? "",
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    countryController.dispose();
    ratingController.dispose();
    super.dispose();
  }

  void savePlayer() async {
    if (!_formKey.currentState!.validate()) return;

    final player = Player(
      id: widget.player?.id,
      name: nameController.text.trim(),
      age: int.parse(ageController.text),
      country: countryController.text.trim(),
      rating: int.parse(ratingController.text),
    );

    if (widget.player == null) {
      await ref
          .read(playerProvider.notifier)
          .addPlayer(player);
    } else {
      await ref
          .read(playerProvider.notifier)
          .updatePlayer(player);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Widget buildField(
    TextEditingController controller,
    String label,
    TextInputType type,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "Required";
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.player != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          editing
              ? "Edit Player"
              : "Add Player",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              buildField(
                nameController,
                "Player Name",
                TextInputType.name,
              ),

              buildField(
                ageController,
                "Age",
                TextInputType.number,
              ),

              buildField(
                countryController,
                "Country",
                TextInputType.text,
              ),

              buildField(
                ratingController,
                "Rating",
                TextInputType.number,
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: savePlayer,
                child: Padding(
                  padding:
                      const EdgeInsets.all(15),
                  child: Text(
                    editing
                        ? "Update Player"
                        : "Add Player",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}