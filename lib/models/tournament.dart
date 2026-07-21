// A chess tournament.
// The status is either "pending" (not played yet) or "completed".
class Tournament {
  final int? id;
  final String name;
  final String status;

  const Tournament({
    this.id,
    required this.name,
    this.status = 'pending',
  });

  // Convert this tournament into a map for the database.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'status': status,
    };
  }

  // Build a tournament from a database row.
  factory Tournament.fromMap(Map<String, Object?> map) {
    return Tournament(
      id: map['id'] as int?,
      name: map['name'] as String,
      status: map['status'] as String,
    );
  }

  bool get isCompleted => status == 'completed';
}
