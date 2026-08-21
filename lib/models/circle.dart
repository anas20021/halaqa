class Circle {
  final String id;
  final String name;
  final String teacherId;

  Circle({
    required this.id,
    required this.name,
    required this.teacherId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'teacherId': teacherId,
    };
  }

  factory Circle.fromMap(Map<String, dynamic> map, String id) {
    return Circle(
      id: id,
      name: map['name'] ?? '',
      teacherId: map['teacherId'] ?? '',
    );
  }
}
