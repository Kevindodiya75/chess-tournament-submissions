class PlayerModel {
  final int? id; // Nullable because it is auto-incremented by SQLite on creation
  final String name;
  final int rating;

  PlayerModel({
    this.id,
    required this.name,
    this.rating = 1200, // Default chess entry rating
  });

  // Convert a PlayerModel object into a Map structure for SQLite insertion/updates
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'rating': rating,
    };
  }

  // Reconstruct a PlayerModel instance from a Map row returned by SQLite
  factory PlayerModel.fromMap(Map<String, dynamic> map) {
    return PlayerModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      rating: map['rating'] as int,
    );
  }

  // Helper method to create a copy of the model with modified fields
  PlayerModel copyWith({
    int? id,
    String? name,
    int? rating,
  }) {
    return PlayerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
    );
  }
}