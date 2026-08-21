import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/models/circle.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/providers/auth_provider.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/widgets/sidebar.dart';

class CircleListScreen extends StatefulWidget {
  const CircleListScreen({super.key});

  @override
  State<CircleListScreen> createState() => _CircleListScreenState();
}

class _CircleListScreenState extends State<CircleListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<CircleProvider>(context, listen: false).fetchCircles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final circleProvider = context.watch<CircleProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    
    final circles = circleProvider.circles.where((c) {
      final search = _searchController.text.toLowerCase();
      return c.name.toLowerCase().contains(search);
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
                _buildToolBar(circleProvider),
                Expanded(
                  child: circleProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildCirclesTable(circles),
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
      color: const Color(0xFFB88E45),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(' الرئيسية / إدارة الحلقات', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildToolBar(CircleProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        children: [
          _buildActionButton('إضافة حلقة', AppTheme.secondaryGold, Icons.add, () => _showAddCircleDialog(context, provider)),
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
          hintText: 'ابحث عن حلقة...',
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    );
  }

  Widget _buildCirclesTable(List<Circle> circles) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(const Color(0xFF235D5F)),
          headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          dataRowHeight: 55,
          columns: const [
            DataColumn(label: Icon(Icons.settings, color: Colors.white, size: 16)),
            DataColumn(label: Text('اسم الحلقة')),
            DataColumn(label: Text('رقم التعريف')),
            DataColumn(label: Text('الإجراءات')),
          ],
          rows: circles.map((c) {
            return DataRow(
              cells: [
                const DataCell(Icon(Icons.settings, size: 16, color: Color(0xFFB88E45))),
                DataCell(Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(c.id, style: TextStyle(color: Colors.grey[600], fontSize: 12))),
                DataCell(Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppTheme.primaryTeal, size: 18),
                      onPressed: () => _showEditCircleDialog(context, Provider.of<CircleProvider>(context, listen: false), c),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                      onPressed: () => _showDeleteDialog(context, Provider.of<CircleProvider>(context, listen: false), c.id),
                    ),
                  ],
                )),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showEditCircleDialog(BuildContext context, CircleProvider provider, Circle circle) {
    final controller = TextEditingController(text: circle.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل الحلقة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'اسم الحلقة الجديد'),
        ),
        actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  provider.updateCircle(Circle(
                    id: circle.id,
                    name: controller.text,
                    teacherId: circle.teacherId,
                  ));
                  Navigator.pop(context);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: const Row(
        children: [
          Text('إجمالي الحلقات: '),
          Spacer(),
        ],
      ),
    );
  }

  void _showAddCircleDialog(BuildContext context, CircleProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة حلقة جديدة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'اسم الحلقة'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                provider.addCircle(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, CircleProvider provider, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الحلقة'),
        content: const Text('هل أنت متأكد من حذف هذه الحلقة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              provider.deleteCircle(id);
              Navigator.pop(context);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
