class Attendance {
  final String id;
  final String studentId;
  final DateTime date;
  final bool isPresent;

  Attendance({
    required this.id,
    required this.studentId,
    required this.date,
    required this.isPresent,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'date': date.toIso8601String(),
      'isPresent': isPresent,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map, String id) {
    return Attendance(
      id: id,
      studentId: map['studentId'] ?? '',
      date: DateTime.parse(map['date']),
      isPresent: map['isPresent'] ?? false,
    );
  }
}

class Progress {
  final String id;
  final String studentId;
  final DateTime date;
  final int hifzAmount; // Amount in pages/thumn/sura
  final int revisionAmount;

  Progress({
    required this.id,
    required this.studentId,
    required this.date,
    required this.hifzAmount,
    required this.revisionAmount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'date': date.toIso8601String(),
      'hifzAmount': hifzAmount,
      'revisionAmount': revisionAmount,
    };
  }

  factory Progress.fromMap(Map<String, dynamic> map, String id) {
    return Progress(
      id: id,
      studentId: map['studentId'] ?? '',
      date: DateTime.parse(map['date']),
      hifzAmount: map['hifzAmount'] ?? 0,
      revisionAmount: map['revisionAmount'] ?? 0,
    );
  }
}
