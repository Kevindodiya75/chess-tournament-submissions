import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/tournament_provider.dart';

class AddTournamentScreen extends ConsumerStatefulWidget {
  final Tournament? tournament;

  const AddTournamentScreen({
    super.key,
    this.tournament,
  });

  @override
  ConsumerState<AddTournamentScreen> createState() =>
      _AddTournamentScreenState();
}

class _AddTournamentScreenState
    extends ConsumerState<AddTournamentScreen> {
  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final dateController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.tournament != null) {
      nameController.text = widget.tournament!.name;
      locationController.text = widget.tournament!.location;
      dateController.text = widget.tournament!.date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.tournament == null
              ? "Add Tournament"
              : "Edit Tournament",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Tournament Name",
                prefixIcon: Icon(Icons.emoji_events),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: "Location",
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Tournament Date",
                prefixIcon: Icon(Icons.calendar_month),
                border: OutlineInputBorder(),
              ),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2035),
                );

                if (pickedDate != null) {
                  dateController.text =
                  "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                }
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                child: Text(
                  widget.tournament == null
                      ? "Save Tournament"
                      : "Update Tournament",
                ),
                onPressed: () async {
                  print("Button Pressed");

                  try {
                    if (nameController.text.trim().isEmpty ||
                        locationController.text.trim().isEmpty ||
                        dateController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill all fields"),
                        ),
                      );
                      return;
                    }
                    final tournament = Tournament(
                      id: widget.tournament?.id,
                      name: nameController.text,
                      location: locationController.text,
                      date: dateController.text,
                    );

                    print("Tournament Created");

                    if (widget.tournament == null) {
                      await ref.read(tournamentProvider.notifier).addTournament(tournament);
                      print("Tournament Saved");
                    } else {
                      await ref.read(tournamentProvider.notifier).updateTournament(tournament);
                      print("Tournament Updated");
                    }

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            widget.tournament == null
                                ? "Tournament added successfully"
                                : "Tournament updated successfully",
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );

                      Navigator.pop(context);
                    }
                  } catch (e) {
                    print("ERROR: $e");

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                },              ),
            ),
          ],
        ),
      ),
    );
  }
}