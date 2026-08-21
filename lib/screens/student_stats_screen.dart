import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/models/student.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:halaqa/providers/student_provider.dart';

class StudentStatsScreen extends StatelessWidget {
  final Student student;

  const StudentStatsScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إحصائيات: ${student.name}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 24),
            _buildStatsGrid(context),
            const SizedBox(height: 24),
            _buildProgressCard(context),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showLogProgressDialog(context),
              icon: const Icon(Icons.add_task),
              label: const Text('تسجيل الحفظ والمراجعة لليوم'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogProgressDialog(BuildContext context) {
    final hifzController = TextEditingController();
    final revisionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل تقدم اليوم'),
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
                // Update student progress in provider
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
                Provider.of<StudentProvider>(context, listen: false).updateStudent(updatedStudent);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تسجيل التقدم وتحديث النقاط')),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          child: Icon(Icons.person, size: 60),
        ),
        const SizedBox(height: 16),
        Text(student.name, style: Theme.of(context).textTheme.headlineSmall),
        Text('المستوى: ${student.hifzLevel}', style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(student.stars, (index) => const Icon(Icons.star, color: Colors.amber, size: 24)),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatItem(context, 'النقاط', student.points.toString(), Icons.emoji_events, Colors.orange),
        _buildStatItem(context, 'إجمالي الحفظ', '${student.totalHifz} صفحة', Icons.check_circle, Colors.green),
        _buildStatItem(context, 'إجمالي المراجعة', '${student.totalRevision} صفحة', Icons.menu_book, Colors.blue),
        _buildStatItem(context, 'النجوم', student.stars.toString(), Icons.star, Colors.amber),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context) {
    // Assuming 30 parts (Ahzab) for calculation, 1 part = 20 pages
    double progress = (student.totalHifz / (30 * 20)).clamp(0.0, 1.0);
    int percentage = (progress * 100).toInt();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('التقدم الكلي في الحفظ (من أصل 30 جزء)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            LinearPercentIndicator(
              lineHeight: 20.0,
              percent: progress,
              center: Text("$percentage%", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              barRadius: const Radius.circular(10),
              progressColor: Theme.of(context).primaryColor,
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text('أكمل الطالب ${student.totalHifz} صفحة'),
          ],
        ),
      ),
    );
  }
}
