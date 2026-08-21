import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/models/teacher.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/widgets/teacher_dialog.dart';

import 'package:halaqa/widgets/sidebar.dart';
import 'package:halaqa/widgets/dashboard_card.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/providers/auth_provider.dart';

class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  final Set<String> _selectedIds = {};
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<CircleProvider>(context, listen: false).fetchAllTeachers());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CircleProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    
    final teachers = provider.allTeachers.where((t) {
      final search = _searchController.text.toLowerCase();
      return t.name.toLowerCase().contains(search) || 
             t.familyName.toLowerCase().contains(search) ||
             t.username.toLowerCase().contains(search);
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(context, user),
                _buildBreadcrumb(),
                _buildToolBar(provider, teachers),
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildTeachersTable(teachers),
                ),
                _buildPagination(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppUser? user) {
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
          Text(
            'تسجيل الخروج',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.logout, size: 18, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      color: const Color(0xFFB88E45), // Specific gold color from screenshot
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(' الرئيسية / إدارة المعلمين', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildToolBar(CircleProvider provider, List<Teacher> teachers) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              _buildActionButton('إضافة', AppTheme.secondaryGold, Icons.add, () => _showTeacherDialog()),
              const SizedBox(width: 8),
              _buildActionButton('تعديل', Colors.grey[200]!, Icons.edit, _selectedIds.length == 1 ? () {
                final teacher = teachers.firstWhere((t) => t.id == _selectedIds.first);
                _showTeacherDialog(teacher: teacher);
              } : null, textColor: Colors.grey[600]!),
              const SizedBox(width: 8),
              _buildActionButton('تكرار', Colors.grey[200]!, Icons.copy, null, textColor: Colors.grey[600]!),
              const SizedBox(width: 8),
              _buildActionButton('حذف', Colors.grey[200]!, Icons.delete, _selectedIds.isNotEmpty ? () {
                _showDeleteConfirm(provider);
              } : null, textColor: Colors.grey[600]!),
              const Spacer(),
              _buildSearchField(),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildUtilityButton('استيراد', AppTheme.primaryTeal),
              const SizedBox(width: 8),
              _buildUtilityButton('طباعة', AppTheme.primaryTeal),
              const SizedBox(width: 8),
              _buildUtilityButton('Excel', AppTheme.primaryTeal),
              const SizedBox(width: 8),
              _buildUtilityButton('إظهار 2', AppTheme.primaryTeal),
              const SizedBox(width: 8),
              _buildUtilityButton('إظهار 30 أسطر', AppTheme.primaryTeal),
            ],
          ),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildUtilityButton(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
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
          hintText: 'ابحث...',
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          suffixIcon: const Icon(Icons.search, size: 18),
        ),
      ),
    );
  }

  Widget _buildTeachersTable(List<Teacher> teachers) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(const Color(0xFF235D5F)), // Dark teal
            headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            dataRowHeight: 50,
            showCheckboxColumn: true,
            columns: const [
              DataColumn(label: Icon(Icons.settings, color: Colors.white, size: 16)),
              DataColumn(label: Text('اسم المستخدم')),
              DataColumn(label: Text('المؤهلات العلمية')),
              DataColumn(label: Text('متزوج؟')),
              DataColumn(label: Text('الوظيفة')),
              DataColumn(label: Text('العنوان')),
              DataColumn(label: Text('تاريخ الميلاد')),
              DataColumn(label: Text('السيرة الذاتية')),
              DataColumn(label: Text('صورة الهوية')),
              DataColumn(label: Text('نوع الهوية')),
              DataColumn(label: Text('رقم الهوية')),
              DataColumn(label: Text('البريد الإلكتروني')),
              DataColumn(label: Text('رقم الهاتف')),
              DataColumn(label: Text('الحلقات')),
              DataColumn(label: Text('الجنس')),
              DataColumn(label: Text('العائلة')),
              DataColumn(label: Text('الاسم')),
            ],
            rows: teachers.map((t) {
              final isSelected = _selectedIds.contains(t.id);
              return DataRow(
                selected: isSelected,
                color: MaterialStateProperty.resolveWith<Color?>((states) {
                  if (isSelected) return const Color(0xFFB88E45).withOpacity(0.3);
                  return null;
                }),
                onSelectChanged: (val) {
                  setState(() {
                    if (val == true) _selectedIds.add(t.id);
                    else _selectedIds.remove(t.id);
                  });
                },
                cells: [
                  DataCell(Icon(Icons.settings, size: 16, color: isSelected ? Colors.white : const Color(0xFFB88E45))),
                  DataCell(Text(t.username)),
                  DataCell(Text(t.qualification ?? '')),
                  DataCell(Text(t.isMarried ? 'نعم' : 'لا')),
                  DataCell(Text(t.job ?? '')),
                  DataCell(Text(t.address ?? '')),
                  DataCell(Text(t.birthDate ?? '')),
                  const DataCell(Icon(Icons.file_present, size: 16)),
                  const DataCell(Icon(Icons.image_outlined, size: 16)),
                  DataCell(Text(t.idType ?? '')),
                  DataCell(Text(t.idNumber ?? '')),
                  DataCell(Text(t.email ?? '')),
                  DataCell(Text(t.phone)),
                  DataCell(Text(t.circleIds.join(', '))),
                  DataCell(Text(t.gender)),
                  DataCell(Text(t.familyName)),
                  DataCell(Text(t.name)),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          _buildUtilityButton('السابق', Colors.grey[300]!),
          const SizedBox(width: 8),
          _buildUtilityButton('1', AppTheme.secondaryGold),
          const SizedBox(width: 8),
          _buildUtilityButton('التالي', Colors.grey[300]!),
          const Spacer(),
        ],
      ),
    );
  }

  void _showTeacherDialog({Teacher? teacher}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TeacherDialog(teacher: teacher),
    );
  }

  void _showDeleteConfirm(CircleProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف ${_selectedIds.length} معلمين؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              for (var id in _selectedIds) {
                await provider.deleteTeacher(id);
              }
              setState(() => _selectedIds.clear());
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
