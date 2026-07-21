import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/player.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final countryController = TextEditingController();
  final ratingController = TextEditingController();

  List<Player> players = [];
  Player? selectedPlayer;

  @override
  void initState() {
    super.initState();
    loadPlayers();
  }

  Future<void> loadPlayers() async {
    players = await DatabaseHelper.instance.getPlayers();
    setState(() {});
  }

  Future<void> addPlayer() async {
    if (nameController.text.isEmpty ||
        ageController.text.isEmpty ||
        countryController.text.isEmpty ||
        ratingController.text.isEmpty) {
      return;
    }

    if (selectedPlayer == null) {
      Player player = Player(
        name: nameController.text,
        age: int.parse(ageController.text),
        country: countryController.text,
        rating: int.parse(ratingController.text),
      );

      await DatabaseHelper.instance.insertPlayer(player);
    } else {
      Player player = Player(
        id: selectedPlayer!.id,
        name: nameController.text,
        age: int.parse(ageController.text),
        country: countryController.text,
        rating: int.parse(ratingController.text),
      );

      await DatabaseHelper.instance.updatePlayer(player);

      selectedPlayer = null;
    }

    nameController.clear();
    ageController.clear();
    countryController.clear();
    ratingController.clear();

    loadPlayers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Player Management"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Player Name",
              ),
            ),
            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Age",
              ),
            ),
            TextField(
              controller: countryController,
              decoration: const InputDecoration(
                labelText: "Country",
              ),
            ),
            TextField(
              controller: ratingController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Rating",
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: addPlayer,
              child: Text(
                selectedPlayer == null ? "Add Player" : "Update Player",
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: players.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      title: Text(players[index].name),
                      subtitle: Text(
                        "Age: ${players[index].age}\n"
                        "Country: ${players[index].country}\n"
                        "Rating: ${players[index].rating}",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              selectedPlayer = players[index];

                              nameController.text = players[index].name;
                              ageController.text =
                                  players[index].age.toString();
                              countryController.text =
                                  players[index].country;
                              ratingController.text =
                                  players[index].rating.toString();

                              setState(() {});
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              await DatabaseHelper.instance.deletePlayer(
                                players[index].id!,
                              );

                              loadPlayers();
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