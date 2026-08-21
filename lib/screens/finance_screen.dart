import 'package:flutter/material.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/widgets/sidebar.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(context),
                _buildBreadcrumb(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('الشؤون المالية', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                ElevatedButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.add),
                                  label: const Text('تسجيل دفعة جديدة'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.secondaryGold,
                                    foregroundColor: Colors.white,
                                  ),
                                )
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: 4,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.green.withOpacity(0.1),
                                    child: const Icon(Icons.attach_money, color: Colors.green),
                                  ),
                                  title: Text('دفعة رسوم اشتراك #${index + 120}'),
                                  subtitle: const Text('التاريخ: 2026-08-21'),
                                  trailing: const Text('+ 5000 د.ج', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                                );
                              },
                            ),
                          )
                        ],
                      ),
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Image.asset('assets/images/logo.png', height: 40, errorBuilder: (c,e,s) => const SizedBox()),
          const Spacer(),
          IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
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
          Text('الرئيسية / الشؤون المالية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}
