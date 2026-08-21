import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/providers/student_provider.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/models/circle.dart';
import 'package:halaqa/models/student.dart';

class HifzRevisionScreen extends StatefulWidget {
  const HifzRevisionScreen({super.key});

  @override
  State<HifzRevisionScreen> createState() => _HifzRevisionScreenState();
}

class _HifzRevisionScreenState extends State<HifzRevisionScreen> {
  String? _selectedCircleId;

  @override
  Widget build(BuildContext context) {
    final circleProvider = Provider.of<CircleProvider>(context);
    final studentProvider = Provider.of<StudentProvider>(context);
    final students = studentProvider.students;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل الحفظ والمراجعة'),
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
                });
                if (value != null) {
                  studentProvider.setSelectedCircle(value);
                }
              },
            ),
          ),

          if (_selectedCircleId == null)
            const Expanded(child: Center(child: Text('يرجى اختيار حلقة لعرض الطلاب')))
          else if (studentProvider.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (students.isEmpty)
            const Expanded(child: Center(child: Text('لا يوجد طلاب في هذه الحلقة')))
          else
            Expanded(
              child: ListView.builder(
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('المستوى الحالي: ${student.hifzLevel}'),
                      trailing: ElevatedButton(
                        onPressed: () => _showProgressDialog(context, student, studentProvider),
                        child: const Text('تسجيل'),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _showProgressDialog(BuildContext context, Student student, StudentProvider provider) {
    final hifzController = TextEditingController();
    final revisionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تسجيل تقدم: ${student.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: hifzController,
              decoration: const InputDecoration(labelText: 'مقدار الحفظ (صفحات)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: revisionController,
              decoration: const InputDecoration(labelText: 'مقدار المراجعة (صفحات)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final hifz = int.tryParse(hifzController.text) ?? 0;
              final revision = int.tryParse(revisionController.text) ?? 0;
              
              if (hifz > 0 || revision > 0) {
                final updatedStudent = Student(
                  id: student.id,
                  name: student.name,
                  age: student.age,
                  phone: student.phone,
                  circleId: student.circleId,
                  hifzLevel: student.hifzLevel,
                  points: student.points + hifz + revision,
                  totalHifz: student.totalHifz + hifz,
                  totalRevision: student.totalRevision + revision,
                );
                provider.updateStudent(updatedStudent);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تسجيل التقدم بنجاح')),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
