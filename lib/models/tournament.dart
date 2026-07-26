class Tournament {
  final int? id;
  final String name;
  final String location;
  final String date;
  final String format;

  Tournament({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.format,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date,
      'format': format,
    };
  }

  factory Tournament.fromMap(Map<String, dynamic> map) {
    return Tournament(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      date: map['date'],
      format: map['format'],
    );
  }
}