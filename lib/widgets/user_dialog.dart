import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/providers/auth_provider.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/utils/app_features.dart';

class UserDialog extends StatefulWidget {
  final Map<String, dynamic>? user;
  final String? userId;

  const UserDialog({super.key, this.user, this.userId});

  @override
  State<UserDialog> createState() => _UserDialogState();
}

class _UserDialogState extends State<UserDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  String _role = 'teacher';
  bool _isLoading = false;
  final Set<String> _selectedFeatures = {};

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _nameController = TextEditingController(text: u?['name']);
    _usernameController = TextEditingController(text: u?['username']);
    _passwordController = TextEditingController(text: u?['password']);
    
    if (u != null && u['role'] != null) {
      _role = u['role'];
    }

    if (u != null && u['accessibleFeatures'] != null) {
      _selectedFeatures.addAll(List<String>.from(u['accessibleFeatures']));
    } else {
      _selectedFeatures.addAll(_role == 'admin' ? AppFeatures.defaultAdminFeatures : AppFeatures.defaultTeacherFeatures);
    }
  }

  void _onRoleChanged(String? newRole) {
    if (newRole == null) return;
    setState(() {
      _role = newRole;
      _selectedFeatures.clear();
      _selectedFeatures.addAll(_role == 'admin' ? AppFeatures.defaultAdminFeatures : AppFeatures.defaultTeacherFeatures);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogHeader(),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField('الاسم الكامل :', _nameController),
                    const SizedBox(height: 16),
                    _buildTextField('اسم المستخدم :', _usernameController),
                    const SizedBox(height: 16),
                    _buildTextField('كلمة المرور :', _passwordController),
                    const SizedBox(height: 16),
                    _buildDropdown('الدور/الصلاحية :', ['admin', 'teacher'], _role, _onRoleChanged),
                    const SizedBox(height: 24),
                    const Text('الصلاحيات والبطاقات المسموحة :', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: ListView(
                        children: AppFeatures.allFeatures.map((feature) {
                          return CheckboxListTile(
                            title: Text(feature, style: const TextStyle(fontSize: 13)),
                            value: _selectedFeatures.contains(feature),
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  _selectedFeatures.add(feature);
                                } else {
                                  _selectedFeatures.remove(feature);
                                }
                              });
                            },
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveUser,
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white) 
                          : Text(widget.user == null ? 'إضافة مستخدم' : 'حفظ التعديلات', style: const TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: AppTheme.primaryTeal,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.user == null ? 'إضافة مستخدم جديد' : 'تعديل بيانات المستخدم',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: (value) => value == null || value.isEmpty ? 'هذا الحقل مطلوب' : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e == 'admin' ? 'مدير' : 'معلم'))).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    final authProvider = context.read<AuthProvider>();

    try {
      if (widget.userId == null) {
        // Add new user
        await authProvider.createUserAccount(
          username: _usernameController.text.trim(),
          password: _passwordController.text.trim(),
          name: _nameController.text.trim(),
          role: _role,
          accessibleFeatures: _selectedFeatures.toList(),
        );
      } else {
        // Update user
        await authProvider.updateUserAccount(widget.userId!, {
          'name': _nameController.text.trim(),
          'username': _usernameController.text.trim(),
          'password': _passwordController.text.trim(),
          'role': _role,
          'accessibleFeatures': _selectedFeatures.toList(),
        });
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.userId == null ? 'تمت إضافة المستخدم بنجاح' : 'تم تعديل المستخدم بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
