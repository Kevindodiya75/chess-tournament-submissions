class TournamentModel {
  final int? id;
  final String title;
  final String description;
  final String status; // 'Upcoming', 'Active', 'Completed'

  TournamentModel({
    this.id,
    required this.title,
    required this.description,
    this.status = 'Upcoming',
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'status': status,
    };
  }

  factory TournamentModel.fromMap(Map<String, dynamic> map) {
    return TournamentModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      status: map['status'] as String,
    );
  }

  TournamentModel copyWith({
    int? id,
    String? title,
    String? description,
    String? status,
  }) {
    return TournamentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }
}