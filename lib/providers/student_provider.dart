import 'dart:async';
import 'package:flutter/material.dart';
import 'package:halaqa/models/student.dart';
import 'package:halaqa/services/firestore_service.dart';

class StudentProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<Student> _students = [];
  bool _isLoading = false;
  String? _selectedCircleId;
  
  StreamSubscription<List<Student>>? _allStudentsSub;
  StreamSubscription<List<Student>>? _circleStudentsSub;

  List<Student> get students => _students;
  bool get isLoading => _isLoading;

  void setSelectedCircle(String? circleId) {
    _selectedCircleId = circleId;
    if (circleId != null) {
      fetchStudentsByCircle(circleId);
    } else {
      _circleStudentsSub?.cancel();
      _students = [];
      notifyListeners();
    }
  }

  Future<void> fetchAllStudents() async {
    _isLoading = true;
    notifyListeners();
    
    await _allStudentsSub?.cancel();
    _allStudentsSub = _firestoreService.getAllStudents().listen((studentList) {
      _students = studentList;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> fetchStudentsByCircle(String circleId) async {
    _isLoading = true;
    notifyListeners();
    
    await _circleStudentsSub?.cancel();
    _circleStudentsSub = _firestoreService.getStudentsByCircle(circleId).listen((studentList) {
      _students = studentList;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addStudent(Student student) async {
    await _firestoreService.addStudent(student);
  }

  Future<void> updateStudent(Student student) async {
    await _firestoreService.updateStudent(student);
  }

  Future<void> deleteStudent(String studentId) async {
    await _firestoreService.deleteStudent(studentId);
  }

  Future<void> recordAttendance(String studentId, bool isPresent) async {
    await _firestoreService.recordAttendance(studentId, isPresent);
  }
  
  @override
  void dispose() {
    _allStudentsSub?.cancel();
    _circleStudentsSub?.cancel();
    super.dispose();
  }
}
