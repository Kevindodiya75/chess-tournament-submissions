class Player {
  final int? id;
  final String name;
  final int age;
  final String country;
  final int rating;

  const Player({
    this.id,
    required this.name,
    required this.age,
    required this.country,
    required this.rating,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'country': country,
      'rating': rating,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      country: map['country'],
      rating: map['rating'],
    );
  }

  Player copyWith({
    int? id,
    String? name,
    int? age,
    String? country,
    int? rating,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      country: country ?? this.country,
      rating: rating ?? this.rating,
    );
  }
}