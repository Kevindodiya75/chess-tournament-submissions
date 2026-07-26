class Player {
  final int? id;
  final String name;
  final int age;
  final int rating;
  final String country;

  Player({
    this.id,
    required this.name,
    required this.age,
    required this.rating,
    required this.country,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'rating': rating,
      'country': country,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      rating: map['rating'],
      country: map['country'],
    );
  }
}