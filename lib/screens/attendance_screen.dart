import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:halaqa/providers/student_provider.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/models/circle.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final Map<String, bool> _attendance = {};
  String? _selectedCircleId;

  @override
  Widget build(BuildContext context) {
    final circleProvider = Provider.of<CircleProvider>(context);
    final studentProvider = Provider.of<StudentProvider>(context);
    final students = studentProvider.students;
    final teachers = circleProvider.teachers;
    String formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل الحضور والغياب'),
      ),
      body: Column(
        children: [
          // Step 1: Circle Selection
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              value: _selectedCircleId,
              decoration: InputDecoration(
                labelText: 'اختر الحلقة',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              items: circleProvider.circles.map((Circle circle) {
                return DropdownMenuItem<String>(
                  value: circle.id,
                  child: Text(circle.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCircleId = value;
                  _attendance.clear();
                });
                if (value != null) {
                  circleProvider.fetchTeachersByCircle(value);
                  studentProvider.setSelectedCircle(value);
                }
              },
            ),
          ),

          if (_selectedCircleId == null)
            const Expanded(child: Center(child: Text('يرجى اختيار حلقة لعرض البيانات')))
          else if (circleProvider.isLoading || studentProvider.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('تاريخ اليوم:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(formattedDate, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  
                  // Teachers Section
                  if (teachers.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('الأساتذة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    ...teachers.map((teacher) => _buildAttendanceTile(teacher.id, teacher.name, true)),
                  ],

                  // Students Section
                  if (students.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('الطلاب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    ...students.map((student) => _buildAttendanceTile(student.id, student.name, false)),
                  ],

                  if (teachers.isEmpty && students.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(child: Text('لا يوجد أساتذة أو طلاب في هذه الحلقة')),
                    ),
                ],
              ),
            ),
          
          if (_selectedCircleId != null && (teachers.isNotEmpty || students.isNotEmpty))
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: () async {
                  // Save attendance for teachers and students
                  for (var teacher in teachers) {
                    final isPresent = _attendance[teacher.id] ?? true;
                    await circleProvider.recordTeacherAttendance(teacher.id, isPresent);
                  }
                  for (var student in students) {
                    final isPresent = _attendance[student.id] ?? true;
                    await studentProvider.recordAttendance(student.id, isPresent);
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حفظ الحضور بنجاح وتحديث النقاط')),
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('حفظ الحضور'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAttendanceTile(String id, String name, bool isTeacher) {
    final isPresent = _attendance[id] ?? true;
    return ListTile(
      title: Text(name),
      subtitle: isTeacher ? const Text('أستاذ', style: TextStyle(fontSize: 12, color: Colors.grey)) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChoiceChip(
            label: const Text('حاضر'),
            selected: isPresent,
            selectedColor: Colors.green.shade200,
            onSelected: (selected) => setState(() => _attendance[id] = true),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('غائب'),
            selected: !isPresent,
            selectedColor: Colors.red.shade200,
            onSelected: (selected) => setState(() => _attendance[id] = false),
          ),
        ],
      ),
    );
  }
}
