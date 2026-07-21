import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tournament.dart';

class TournamentScreen extends StatefulWidget {
  const TournamentScreen({super.key});

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> {
  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final dateController = TextEditingController();

  List<Tournament> tournaments = [];
  Tournament? selectedTournament;

  @override
  void initState() {
    super.initState();
    loadTournaments();
  }

  Future<void> loadTournaments() async {
    tournaments = await DatabaseHelper.instance.getTournaments();
    setState(() {});
  }

  Future<void> addTournament() async {
    if (nameController.text.isEmpty ||
        locationController.text.isEmpty ||
        dateController.text.isEmpty) {
      return;
    }

    if (selectedTournament == null) {
      Tournament tournament = Tournament(
        name: nameController.text,
        location: locationController.text,
        date: dateController.text,
      );

      await DatabaseHelper.instance.insertTournament(tournament);
    } else {
      Tournament tournament = Tournament(
        id: selectedTournament!.id,
        name: nameController.text,
        location: locationController.text,
        date: dateController.text,
      );

      await DatabaseHelper.instance.updateTournament(tournament);

      selectedTournament = null;
    }

    nameController.clear();
    locationController.clear();
    dateController.clear();

    loadTournaments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tournament Management"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Tournament Name",
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: "Location",
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: "Date",
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: addTournament,
              child: Text(
                selectedTournament == null
                    ? "Add Tournament"
                    : "Update Tournament",
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: tournaments.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      title: Text(tournaments[index].name),

                      subtitle: Text(
                        "Location: ${tournaments[index].location}\n"
                        "Date: ${tournaments[index].date}",
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              selectedTournament = tournaments[index];

                              nameController.text =
                                  tournaments[index].name;
                              locationController.text =
                                  tournaments[index].location;
                              dateController.text =
                                  tournaments[index].date;

                              setState(() {});
                            },
                          ),

                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              await DatabaseHelper.instance
                                  .deleteTournament(
                                tournaments[index].id!,
                              );

                              loadTournaments();
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}