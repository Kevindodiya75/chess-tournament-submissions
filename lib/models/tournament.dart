class Tournament {
  final int? id;
  final String name;
  final String location;
  final String date;
  final String status;

  const Tournament({this.id, required this.name, required this.location, required this.date, this.status = 'upcoming'});

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'location': location,
        'date': date,
        'status': status,
      };

  factory Tournament.fromMap(Map<String, Object?> map) => Tournament(
        id: map['id'] as int?,
        name: map['name'] as String,
        location: map['location'] as String,
        date: map['date'] as String,
        status: (map['status'] as String?) ?? 'upcoming',
      );
}
