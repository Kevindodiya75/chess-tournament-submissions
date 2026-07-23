class Tournament {
  final int? id;
  final String name;
  final String createdDate;
  final bool isArchived;
  final bool isCompleted;

  const Tournament({
    this.id,
    required this.name,
    required this.createdDate,
    this.isArchived = false,
    this.isCompleted = false,
  });

  Tournament copyWith({
    int? id,
    String? name,
    String? createdDate,
    bool? isArchived,
    bool? isCompleted,
  }) {
    return Tournament(
      id: id ?? this.id,
      name: name ?? this.name,
      createdDate: createdDate ?? this.createdDate,
      isArchived: isArchived ?? this.isArchived,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdDate': createdDate,
      'isArchived': isArchived ? 1 : 0,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Tournament.fromMap(Map<String, dynamic> map) {
    return Tournament(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdDate: map['createdDate'] as String,
      isArchived: (map['isArchived'] as int? ?? 0) == 1,
      isCompleted: (map['isCompleted'] as int? ?? 0) == 1,
    );
  }
}
