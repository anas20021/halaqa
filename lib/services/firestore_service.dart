import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:halaqa/models/student.dart';
import 'package:halaqa/models/teacher.dart';
import 'package:halaqa/models/circle.dart';

class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // --- Students ---
  Stream<List<Student>> getAllStudents() {
    return _db.collection('students').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Student.fromMap(doc.data(), doc.id)).toList());
  }

  Stream<List<Student>> getStudentsByCircle(String circleId) {
    return _db.collection('students')
        .where('circleId', isEqualTo: circleId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Student.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addStudent(Student student) {
    // If student has an ID (e.g. from local creation), use it, otherwise let Firestore generate one
    final docRef = student.id.isEmpty 
      ? _db.collection('students').doc() 
      : _db.collection('students').doc(student.id);
    return docRef.set(student.toMap());
  }

  Future<void> updateStudent(Student student) {
    return _db.collection('students').doc(student.id).set(student.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteStudent(String studentId) {
    return _db.collection('students').doc(studentId).delete();
  }

  // --- Teachers ---
  Stream<List<Teacher>> getTeachersByCircle(String circleId) {
    return _db.collection('teachers')
        .where('circleIds', arrayContains: circleId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Teacher.fromMap(doc.data(), doc.id)).toList());
  }

  Stream<List<Teacher>> getAllTeachers() {
    return _db.collection('teachers').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Teacher.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addTeacher(Teacher teacher) {
    final docRef = teacher.id.isEmpty 
      ? _db.collection('teachers').doc() 
      : _db.collection('teachers').doc(teacher.id);
    return docRef.set(teacher.toMap());
  }

  Future<void> updateTeacher(Teacher teacher) {
    return _db.collection('teachers').doc(teacher.id).set(teacher.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteTeacher(String teacherId) {
    return _db.collection('teachers').doc(teacherId).delete();
  }

  // --- Users ---
  Future<void> addUser(Map<String, dynamic> userData, {String? userId}) {
    final docRef = userId != null 
      ? _db.collection('users').doc(userId) 
      : _db.collection('users').doc();
    return docRef.set(userData, SetOptions(merge: true));
  }

  // --- Circles ---
  Stream<List<Circle>> getCircles() {
    return _db.collection('circles').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Circle.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addCircle(Circle circle) {
    final docRef = circle.id.isEmpty 
      ? _db.collection('circles').doc() 
      : _db.collection('circles').doc(circle.id);
    return docRef.set(circle.toMap());
  }

  Future<void> updateCircle(Circle circle) {
    return _db.collection('circles').doc(circle.id).set(circle.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteCircle(String circleId) {
    return _db.collection('circles').doc(circleId).delete();
  }

  // --- Attendance ---
  Future<void> recordAttendance(String studentId, bool isPresent) async {
    final now = DateTime.now();
    final dateStr = "${now.year}-${now.month}-${now.day}";
    
    await _db.collection('attendance').add({
      'studentId': studentId,
      'date': dateStr,
      'isPresent': isPresent,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Update student points
    final pointChange = isPresent ? 1 : -1;
    await _db.collection('students').doc(studentId).update({
      'points': FieldValue.increment(pointChange),
    });
  }

  Future<void> recordTeacherAttendance(String teacherId, bool isPresent) async {
    final now = DateTime.now();
    final dateStr = "${now.year}-${now.month}-${now.day}";
    
    await _db.collection('teacher_attendance').add({
      'teacherId': teacherId,
      'date': dateStr,
      'isPresent': isPresent,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> migrateData() async {
    // 1. تحديث جميع الطلاب ليصبح لديهم حلقة افتراضية
    final students = await _db.collection('students').get();
    for (var doc in students.docs) {
      if (doc.data()['circleId'] == null) {
        await doc.reference.update({'circleId': 'default_circle'});
      }
    }

    // 2. تحديث جميع الأساتذة ليصبح لديهم مصفوفة حلقات
    final teachers = await _db.collection('teachers').get();
    for (var doc in teachers.docs) {
      if (doc.data()['circleIds'] == null) {
        // تحويل circleId القديم (إن وجد) إلى مصفوفة circleIds
        String? oldId = doc.data()['circleId'];
        await doc.reference.update({
          'circleIds': oldId != null ? [oldId] : ['default_circle'],
        });
        // حذف الحقل القديم لضمان النظافة
        await doc.reference.update({'circleId': FieldValue.delete()});
      }
    }
  }
}
