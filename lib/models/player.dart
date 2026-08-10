class Player {
  final int? id;
  final String name;
  final String email;
  final int rating;

  const Player({this.id, required this.name, required this.email, required this.rating});

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'rating': rating,
      };

  factory Player.fromMap(Map<String, Object?> map) => Player(
        id: map['id'] as int?,
        name: map['name'] as String,
        email: map['email'] as String,
        rating: (map['rating'] as int?) ?? 0,
      );

  Player copyWith({int? id, String? name, String? email, int? rating}) => Player(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        rating: rating ?? this.rating,
      );
}
