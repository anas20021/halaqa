import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/providers/auth_provider.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/screens/home_screen.dart';
import 'package:halaqa/screens/student_list_screen.dart';
import 'package:halaqa/screens/teacher_list_screen.dart';
import 'package:halaqa/screens/circle_list_screen.dart';
import 'package:halaqa/screens/attendance_screen.dart';
import 'package:halaqa/screens/parents_screen.dart';
import 'package:halaqa/screens/reports_screen.dart';
import 'package:halaqa/screens/golden_record_screen.dart';
import 'package:halaqa/widgets/teacher_dialog.dart';
import 'package:halaqa/screens/user_list_screen.dart';
import 'package:halaqa/screens/profile_screen.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final isAdmin = user?.role == UserRole.admin;
    final accessibleFeatures = user?.accessibleFeatures ?? [];

    bool hasFeature(String feature) {
      return accessibleFeatures.contains(feature);
    }

    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        children: [
          _buildHeader(),
          _buildUserInfo(user),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _SidebarItem(
                  icon: Icons.dashboard_outlined,
                  label: 'لوحة القيادة',
                  isActive: true,
                  onTap: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
                  },
                ),
                _SidebarItem(
                  icon: Icons.mail_outline,
                  label: 'الرسائل',
                  onTap: () {},
                ),
                if (hasFeature('الإعدادات'))
                  _SidebarItem(
                    icon: Icons.settings_outlined,
                    label: 'الإعدادات',
                    onTap: () {},
                  ),
                const _SidebarSection(title: 'الشؤون الإدارية'),
                if (hasFeature('الطلاب'))
                  _SidebarItem(
                    icon: Icons.person_outline,
                    label: 'الطلاب',
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StudentListScreen()));
                    },
                  ),
                if (hasFeature('المعلمين'))
                  _SidebarItem(
                    icon: Icons.person_pin_outlined,
                    label: 'المعلمين',
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const TeacherListScreen()),
                      );
                    },
                  ),
                if (hasFeature('المعلمين'))
                  _SidebarItem(
                    icon: Icons.person_add_outlined,
                    label: 'إضافة معلم جديد',
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => TeacherDialog(),
                      );
                    },
                  ),
                if (hasFeature('أولياء الأمور'))
                  _SidebarItem(
                    icon: Icons.family_restroom_outlined,
                    label: 'أولياء الأمور',
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ParentsScreen()));
                    },
                  ),
                if (hasFeature('الحلقات'))
                  _SidebarItem(
                    icon: Icons.list_alt_outlined,
                    label: 'الحلقات',
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CircleListScreen()));
                    },
                  ),
                if (hasFeature('الموظفين'))
                  _SidebarItem(
                    icon: Icons.badge_outlined,
                    label: 'الموظفين',
                    onTap: () {},
                  ),
                if (hasFeature('المستخدمين والصلاحيات'))
                  _SidebarItem(
                    icon: Icons.admin_panel_settings_outlined,
                    label: 'المستخدمين والصلاحيات',
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const UserListScreen()));
                    },
                  ),
                const _SidebarSection(title: 'الشؤون التعليمية'),
                if (hasFeature('المقرأة الإلكترونية'))
                  _SidebarItem(
                    icon: Icons.video_library_outlined,
                    label: 'المقرأة الإلكترونية',
                    onTap: () {},
                  ),
                if (hasFeature('الحفظ والمراجعة'))
                  _SidebarItem(
                    icon: Icons.menu_book_outlined,
                    label: 'الحفظ والمراجعة',
                    onTap: () {},
                  ),
                if (hasFeature('الحضور والغياب'))
                  _SidebarItem(
                    icon: Icons.fact_check_outlined,
                    label: 'الحضور',
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AttendanceScreen()));
                    },
                  ),
                if (hasFeature('الخطط والمقررات'))
                  _SidebarItem(
                    icon: Icons.assignment_outlined,
                    label: 'الخطط والمقررات',
                    onTap: () {},
                  ),
                if (hasFeature('التقارير'))
                  _SidebarItem(
                    icon: Icons.description_outlined,
                    label: 'التقارير',
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
                    },
                  ),
                if (hasFeature('الإحصاءات'))
                  _SidebarItem(
                    icon: Icons.analytics_outlined,
                    label: 'الإحصاءات',
                    onTap: () {},
                  ),
                if (hasFeature('السجل الذهبي'))
                  _SidebarItem(
                    icon: Icons.stars_outlined,
                    label: 'السجل الذهبي',
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GoldenRecordScreen()));
                    },
                  ),
                if (hasFeature('إعداد البطاقات'))
                  _SidebarItem(
                    icon: Icons.badge_outlined,
                    label: 'إعداد البطاقات',
                    onTap: () {},
                  ),
                const _SidebarSection(title: 'إدارة المحتوى'),
                if (hasFeature('الموقع الالكتروني'))
                  _SidebarItem(
                    icon: Icons.language_outlined,
                    label: 'الموقع الإلكتروني',
                    onTap: () {},
                  ),
                if (hasFeature('الموقع الالكتروني'))
                  _SidebarItem(
                    icon: Icons.app_registration_outlined,
                    label: 'تسجيلات الطلاب الجدد',
                    onTap: () {},
                  ),
                if (hasFeature('الموقع الالكتروني'))
                  _SidebarItem(
                    icon: Icons.newspaper_outlined,
                    label: 'الأخبار والإعلانات',
                    onTap: () {},
                  ),
                if (hasFeature('المكتبة'))
                  _SidebarItem(
                    icon: Icons.menu_book_outlined,
                    label: 'المكتبة',
                    onTap: () {},
                  ),
                const Divider(),
                _SidebarItem(
                  icon: Icons.person_outline,
                  label: 'الملف الشخصي',
                  onTap: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                  },
                ),
                _SidebarItem(
                  icon: Icons.logout,
                  label: 'تسجيل الخروج',
                  iconColor: Colors.red,
                  onTap: () => auth.logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.mosque, color: AppTheme.primaryTeal, size: 24),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'المدرسة القرآنية',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppTheme.primaryTeal,
                ),
              ),
              Text(
                'لمسجد علي بن أبي طالب',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo(AppUser? user) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: AppTheme.primaryTeal.withOpacity(0.1),
            child: user?.profileImageUrl != null
                ? ClipOval(child: Image.network(user!.profileImageUrl!))
                : const Icon(Icons.person, size: 40, color: AppTheme.primaryTeal),
          ),
          const SizedBox(height: 12),
          Text(
            user?.name ?? 'مستخدم',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            user?.role == UserRole.admin ? 'المشرف العام' : 'معلم',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color? iconColor;

  const _SidebarItem({
    required this.icon,
    required this.label,
    this.isActive = false,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryTeal : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        leading: Icon(
          icon,
          color: isActive ? Colors.white : (iconColor ?? Colors.grey[700]),
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[800],
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  final String title;
  const _SidebarSection({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 24, top: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppTheme.secondaryGold,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
