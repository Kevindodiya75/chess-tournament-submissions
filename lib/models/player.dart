// A single chess player.
class Player {
  final int? id;
  final String name;

  const Player({this.id, required this.name});

  // Convert this player into a map for the database.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  // Build a player from a database row.
  factory Player.fromMap(Map<String, Object?> map) {
    return Player(
      id: map['id'] as int?,
      name: map['name'] as String,
    );
  }
}
