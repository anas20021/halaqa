class Student {
  final String id;
  final String name;
  final int age;
  final String? phone;
  final String circleId;
  final String hifzLevel; // e.g. "5 أحزاب"
  final int points;
  final int totalHifz; // e.g. in pages or parts
  final int totalRevision;

  Student({
    required this.id,
    required this.name,
    required this.age,
    this.phone,
    required this.circleId,
    required this.hifzLevel,
    this.points = 0,
    this.totalHifz = 0,
    this.totalRevision = 0,
  });

  int get stars => (totalHifz ~/ 5); // 1 star per 5 parts (Ahzab)

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'phone': phone,
      'circleId': circleId,
      'hifzLevel': hifzLevel,
      'points': points,
      'totalHifz': totalHifz,
      'totalRevision': totalRevision,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map, String id) {
    return Student(
      id: id,
      name: map['name'] ?? '',
      age: map['age'] ?? 0,
      phone: map['phone'],
      circleId: map['circleId'] ?? '',
      hifzLevel: map['hifzLevel'] ?? '',
      points: map['points'] ?? 0,
      totalHifz: map['totalHifz'] ?? 0,
      totalRevision: map['totalRevision'] ?? 0,
    );
  }
}
