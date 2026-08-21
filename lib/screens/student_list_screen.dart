import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/models/student.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/providers/student_provider.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/providers/auth_provider.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/widgets/sidebar.dart';

import 'package:halaqa/models/circle.dart';
import 'package:halaqa/widgets/student_dialog.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final Set<String> _selectedIds = {};
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<StudentProvider>(context, listen: false).fetchAllStudents();
      Provider.of<CircleProvider>(context, listen: false).fetchCircles();
    });
  }

  void _showStudentDialog({Student? student}) {
    showDialog(
      context: context,
      builder: (context) => StudentDialog(student: student),
    );
  }

  void _deleteSelected(StudentProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الطلاب'),
        content: Text('هل أنت متأكد من حذف ${_selectedIds.length} من الطلاب؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(
            onPressed: () async {
              try {
                for (var id in _selectedIds) {
                  await provider.deleteStudent(id);
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم الحذف بنجاح')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('خطأ أثناء الحذف: $e')),
                  );
                }
              } finally {
                setState(() => _selectedIds.clear());
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    
    final students = studentProvider.students.where((s) {
      final search = _searchController.text.toLowerCase();
      return s.name.toLowerCase().contains(search);
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                _buildBreadcrumb(),
                _buildToolBar(studentProvider, students),
                Expanded(
                  child: studentProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildStudentsTable(students),
                ),
                _buildPagination(students.length),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final auth = context.read<AuthProvider>();
    return Container(
      height: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 40,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.mosque, color: AppTheme.primaryTeal),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.notifications_none, color: Colors.grey),
          const SizedBox(width: 20),
          const Icon(Icons.language, color: Colors.grey),
          const SizedBox(width: 20),
          const Icon(Icons.wb_sunny_outlined, color: Colors.grey),
          const Spacer(),
          InkWell(
            onTap: () async {
              await auth.logout();
            },
            child: Row(
              children: [
                Text(
                  'تسجيل الخروج',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.logout, size: 18, color: Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      color: const Color(0xFFB88E45),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(' الرئيسية / إدارة الطلاب', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildToolBar(StudentProvider provider, List<Student> students) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        children: [
          _buildActionButton('إضافة', AppTheme.secondaryGold, Icons.add, () => _showStudentDialog()),
          const SizedBox(width: 8),
          _buildActionButton('تعديل', Colors.grey[200]!, Icons.edit, _selectedIds.length == 1 ? () {
            final student = students.firstWhere((s) => s.id == _selectedIds.first);
            _showStudentDialog(student: student);
          } : null, textColor: Colors.grey[600]!),
          const SizedBox(width: 8),
          _buildActionButton('حذف', Colors.grey[200]!, Icons.delete, _selectedIds.isNotEmpty ? () => _deleteSelected(provider) : null, textColor: Colors.grey[600]!),
          const Spacer(),
          _buildSearchField(),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, IconData icon, VoidCallback? onTap, {Color textColor = Colors.white}) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: Text(label),
    );
  }

  Widget _buildSearchField() {
    return SizedBox(
      width: 200,
      height: 35,
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'ابحث عن طالب...',
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    );
  }

  Widget _buildStudentsTable(List<Student> students) {
    final circleProvider = context.watch<CircleProvider>();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(const Color(0xFF235D5F)),
            headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            showCheckboxColumn: true,
            columns: const [
              DataColumn(label: Icon(Icons.settings, color: Colors.white, size: 16)),
              DataColumn(label: Text('الاسم')),
              DataColumn(label: Text('الحلقة')),
              DataColumn(label: Text('النقاط')),
              DataColumn(label: Text('المستوى')),
              DataColumn(label: Text('العمر')),
              DataColumn(label: Text('الهاتف')),
            ],
            rows: students.map((s) {
              final isSelected = _selectedIds.contains(s.id);
              final circleName = circleProvider.circles
                  .firstWhere((c) => c.id == s.circleId, orElse: () => Circle(id: '', name: 'غير محدد', teacherId: ''))
                  .name;
              return DataRow(
                selected: isSelected,
                onSelectChanged: (val) {
                  setState(() {
                    if (val == true) _selectedIds.add(s.id);
                    else _selectedIds.remove(s.id);
                  });
                },
                cells: [
                  DataCell(Icon(Icons.settings, size: 16, color: isSelected ? Colors.white : const Color(0xFFB88E45))),
                  DataCell(Text(s.name)),
                  DataCell(Text(circleName)),
                  DataCell(Text(s.points.toString())),
                  DataCell(Text(s.hifzLevel)),
                  DataCell(Text(s.age.toString())),
                  DataCell(Text(s.phone ?? '')),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPagination(int total) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Text('إجمالي الطلاب: $total'),
          const Spacer(),
          const Text('صفحة 1 من 1'),
        ],
      ),
    );
  }
}
