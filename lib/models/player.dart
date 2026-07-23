class Player {
  final int? id;
  final String name;
  final int elo;
  final String? birth; // stored as DD-MM-YYYY string
  final String? phone;
  final String? address;

  const Player({
    this.id,
    required this.name,
    this.elo = 900,
    this.birth,
    this.phone,
    this.address,
  });

  Player copyWith({
    int? id,
    String? name,
    int? elo,
    String? birth,
    String? phone,
    String? address,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      elo: elo ?? this.elo,
      birth: birth ?? this.birth,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'elo': elo,
      'birth': birth,
      'phone': phone,
      'address': address,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'] as int?,
      name: map['name'] as String,
      elo: map['elo'] as int? ?? 900,
      birth: map['birth'] as String?,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
    );
  }
}
