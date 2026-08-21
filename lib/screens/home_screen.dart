import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/providers/auth_provider.dart';
import 'package:halaqa/providers/student_provider.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/widgets/sidebar.dart';
import 'package:halaqa/widgets/dashboard_card.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/screens/student_list_screen.dart';
import 'package:halaqa/screens/teacher_list_screen.dart';
import 'package:halaqa/screens/circle_list_screen.dart';
import 'package:halaqa/screens/attendance_screen.dart';
import 'package:halaqa/screens/user_list_screen.dart';
import 'package:halaqa/screens/ranking_screen.dart';
import 'package:halaqa/screens/parents_screen.dart';
import 'package:halaqa/screens/finance_screen.dart';
import 'package:halaqa/screens/reports_screen.dart';
import 'package:halaqa/screens/exams_screen.dart';
import 'package:halaqa/screens/golden_record_screen.dart';
import 'package:halaqa/screens/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final isAdmin = user?.role == UserRole.admin;
    
    debugPrint('Current User: ${user?.name}, Role: ${user?.role}, isAdmin: $isAdmin');

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Row(
        children: [
          // Sidebar
          const Sidebar(),
          
          // Main Content
          Expanded(
            child: Column(
              children: [
                _buildHeader(context, user),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isAdmin) _buildAdminStats(context),
                        const SizedBox(height: 24),
                        _buildWelcomeCard(user),
                        const SizedBox(height: 24),
                        _buildDashboardGrid(context, isAdmin),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppUser? user) {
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
            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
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

  Widget _buildWelcomeCard(AppUser? user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.primaryTeal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مرحبا بك ، ${user?.name ?? 'مستخدم'}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'مرحبا بك في المنصة ، يسر الله لك القيام بمهمتك السامية',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryTeal,
            ),
            child: const Text('ملخص اليوم'),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminStats(BuildContext context) {
    final studentCount = context.watch<StudentProvider>().students.length;
    final teacherCount = context.watch<CircleProvider>().allTeachers.length;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'المدرسة القرآنية لمسجد علي بن أبي طالب رضي الله عنه',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('الطلاب', studentCount.toString()),
              _buildStatItem('المعلمين', teacherCount.toString()),
              _buildStatItem('الأولياء', '0'),
              _buildStatItem('الموظفين', '0'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primaryTeal,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ],
    );
  }

  Widget _buildDashboardGrid(BuildContext context, bool isAdmin) {
    final auth = context.watch<AuthProvider>();
    final accessibleFeatures = auth.currentUser?.accessibleFeatures ?? [];
    
    // Get all cards appropriate for the role
    final allCards = isAdmin ? _getAdminCards(context) : _getTeacherCards(context);
    
    // Filter cards based on permissions
    // We match the feature name with the beginning of the card title (e.g. 'الطلاب 173' starts with 'الطلاب')
    final cards = allCards.where((card) {
      // Find a matching feature
      return accessibleFeatures.any((feature) => (card as DashboardCard).title.startsWith(feature));
    }).toList();
    
    if (cards.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text('لا تملك صلاحيات لعرض أي بطاقات حالياً.', style: TextStyle(fontSize: 16)),
        ),
      );
    }
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isAdmin ? 4 : 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.5,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => cards[index],
    );
  }


  List<Widget> _getAdminCards(BuildContext context) {
    final studentCount = context.watch<StudentProvider>().students.length;
    final teacherCount = context.watch<CircleProvider>().teachers.length;
    final circleCount = context.watch<CircleProvider>().circles.length;
    
    return [
      DashboardCard(
        title: 'الطلاب $studentCount',
        icon: Icons.school,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentListScreen()));
        },
      ),
      DashboardCard(
        title: 'المستخدمين والصلاحيات',
        icon: Icons.admin_panel_settings,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const UserListScreen()));
        },
      ),
      DashboardCard(
        title: 'المعلمين $teacherCount',
        icon: Icons.person_pin,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherListScreen()));
        },
      ),
      DashboardCard(
        title: 'الحلقات $circleCount',
        icon: Icons.groups,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CircleListScreen()));
        },
      ),
      DashboardCard(
        title: 'أولياء الأمور 0',
        icon: Icons.family_restroom,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentsScreen()));
        },
      ),
      DashboardCard(
        title: 'التقارير',
        icon: Icons.description,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
        },
      ),
      DashboardCard(
        title: 'الإحصاءات',
        icon: Icons.analytics,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الخطط والمقررات',
        icon: Icons.assignment,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الاختبارات',
        icon: Icons.quiz,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamsScreen()));
        },
      ),
      DashboardCard(
        title: 'إعداد البطاقات',
        icon: Icons.badge,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'السجل الذهبي',
        icon: Icons.stars,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const GoldenRecordScreen()));
        },
      ),
      DashboardCard(
        title: 'المقرأة الإلكترونية',
        icon: Icons.video_library,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'المكتبة',
        icon: Icons.menu_book,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الشؤون المالية',
        icon: Icons.account_balance_wallet,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const FinanceScreen()));
        },
      ),
      DashboardCard(
        title: 'الموظفين 0',
        icon: Icons.badge,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الموقع الالكتروني',
        icon: Icons.language,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الإعدادات',
        icon: Icons.settings,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {},
      ),
      DashboardCard(
        title: 'نقاط التحفيز',
        icon: Icons.emoji_events,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الإشعارات',
        icon: Icons.notifications_active,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'طلبات الموظفين',
        icon: Icons.person_add_alt,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'يوم الهمة',
        icon: Icons.bolt,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
    ];
  }


  List<Widget> _getTeacherCards(BuildContext context) {
    return [
      DashboardCard(
        title: 'الطلاب',
        icon: Icons.school,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentListScreen()));
        },
      ),
      DashboardCard(
        title: 'الحفظ والمراجعة',
        icon: Icons.menu_book,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الحضور والغياب',
        icon: Icons.fact_check,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceScreen()));
        },
      ),
      DashboardCard(
        title: 'التقارير',
        icon: Icons.description,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الطلبات الإدارية',
        icon: Icons.person_add_alt,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'المقرأة الإلكترونية',
        icon: Icons.video_library,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الخطط والمقررات',
        icon: Icons.assignment,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'السجل الذهبي',
        icon: Icons.stars,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
      DashboardCard(
        title: 'بطاقات الطلاب',
        icon: Icons.badge,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {},
      ),
      DashboardCard(
        title: 'الملف الشخصي',
        icon: Icons.person,
        backgroundColor: AppTheme.secondaryGold,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
        },
      ),
      DashboardCard(
        title: 'الاختبارات',
        icon: Icons.quiz,
        backgroundColor: AppTheme.primaryTeal,
        onTap: () {},
      ),
    ];
  }

}

