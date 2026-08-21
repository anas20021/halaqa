import 'dart:async';
import 'package:flutter/material.dart';
import 'package:halaqa/models/circle.dart';
import 'package:halaqa/models/teacher.dart';
import 'package:halaqa/services/firestore_service.dart';

class CircleProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<Circle> _circles = [];
  List<Teacher> _circleTeachers = [];
  List<Teacher> _allTeachers = [];
  bool _isLoading = false;
  
  StreamSubscription<List<Circle>>? _circlesSub;
  StreamSubscription<List<Teacher>>? _allTeachersSub;
  StreamSubscription<List<Teacher>>? _circleTeachersSub;

  List<Circle> get circles => _circles;
  List<Teacher> get teachers => _circleTeachers;
  List<Teacher> get allTeachers => _allTeachers;
  bool get isLoading => _isLoading;

  Future<void> fetchCircles() async {
    _isLoading = true;
    notifyListeners();
    
    await _circlesSub?.cancel();
    _circlesSub = _firestoreService.getCircles().listen((circleList) {
      _circles = circleList;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> fetchAllTeachers() async {
    _isLoading = true;
    notifyListeners();
    
    await _allTeachersSub?.cancel();
    _allTeachersSub = _firestoreService.getAllTeachers().listen((teacherList) {
      _allTeachers = teacherList;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> fetchTeachersByCircle(String circleId) async {
    _isLoading = true;
    notifyListeners();
    
    await _circleTeachersSub?.cancel();
    _circleTeachersSub = _firestoreService.getTeachersByCircle(circleId).listen((teacherList) {
      _circleTeachers = teacherList;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addCircle(String name) async {
    await _firestoreService.addCircle(Circle(id: '', name: name, teacherId: ''));
  }

  Future<void> updateCircle(Circle circle) async {
    await _firestoreService.updateCircle(circle);
  }

  Future<void> deleteCircle(String id) async {
    await _firestoreService.deleteCircle(id);
  }

  Future<void> addTeacher(Teacher teacher) async {
    await _firestoreService.addTeacher(teacher);
  }

  Future<void> updateTeacher(Teacher teacher) async {
    await _firestoreService.updateTeacher(teacher);
  }

  Future<void> deleteTeacher(String id) async {
    await _firestoreService.deleteTeacher(id);
  }

  Future<void> recordTeacherAttendance(String teacherId, bool isPresent) async {
    await _firestoreService.recordTeacherAttendance(teacherId, isPresent);
  }
  
  @override
  void dispose() {
    _circlesSub?.cancel();
    _allTeachersSub?.cancel();
    _circleTeachersSub?.cancel();
    super.dispose();
  }
}
