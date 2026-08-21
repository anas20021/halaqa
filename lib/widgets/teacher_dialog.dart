import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/models/teacher.dart';
import 'package:halaqa/models/circle.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/providers/auth_provider.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/models/app_user.dart';
import 'package:halaqa/services/firestore_service.dart';

class TeacherDialog extends StatefulWidget {
  final Teacher? teacher;

  const TeacherDialog({super.key, this.teacher});

  @override
  State<TeacherDialog> createState() => _TeacherDialogState();
}

class _TeacherDialogState extends State<TeacherDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _familyNameController;
  late TextEditingController _nameEnController;
  late TextEditingController _familyNameEnController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _birthDateController;
  late TextEditingController _addressController;
  late TextEditingController _jobController;
  late TextEditingController _qualificationController;
  late TextEditingController _ijazasController;

  String _gender = 'ذكر';
  bool _isMarried = false;
  bool _showOnWebsite = true;
  List<String> _selectedCircleIds = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final t = widget.teacher;
    _nameController = TextEditingController(text: t?.name);
    _familyNameController = TextEditingController(text: t?.familyName);
    _nameEnController = TextEditingController(text: t?.nameEn);
    _familyNameEnController = TextEditingController(text: t?.familyNameEn);
    _phoneController = TextEditingController(text: t?.phone);
    _emailController = TextEditingController(text: t?.email);
    _usernameController = TextEditingController(text: t?.username);
    _passwordController = TextEditingController();
    _birthDateController = TextEditingController(text: t?.birthDate);
    _addressController = TextEditingController(text: t?.address);
    _jobController = TextEditingController(text: t?.job);
    _qualificationController = TextEditingController(text: t?.qualification);
    _ijazasController = TextEditingController(text: t?.ijazas);

    if (t != null) {
      _gender = t.gender;
      _isMarried = t.isMarried;
      _showOnWebsite = t.showOnWebsite;
      _selectedCircleIds = List.from(t.circleIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 900,
        height: 800,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            _buildDialogHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(Icons.person, 'المعلومات الشخصية للمعلم'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('الاسم :', _nameController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTextField('العائلة :', _familyNameController)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('الاسم بالأجنبي :', _nameEnController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTextField('العائلة بالأجنبي :', _familyNameEnController)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildCircleSelector(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildDropdown('الجنس :', ['ذكر', 'أنثى'], _gender, (val) => setState(() => _gender = val!))),
                          const SizedBox(width: 16),
                          Expanded(child: _buildDropdown('متزوج؟ :', ['نعم', 'لا'], _isMarried ? 'نعم' : 'لا', (val) => setState(() => _isMarried = val == 'نعم'))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('تاريخ الميلاد :', _birthDateController, isDate: true)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTextField('رقم الهاتف :', _phoneController)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('البريد الإلكتروني :', _emailController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTextField('العنوان :', _addressController)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('الوظيفة :', _jobController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTextField('المؤهلات العلمية :', _qualificationController)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('الاجازات المتحصل عليها :', _ijazasController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildDropdown('يعرض على واجهة الموقع؟ :', ['نعم', 'لا'], _showOnWebsite ? 'نعم' : 'لا', (val) => setState(() => _showOnWebsite = val == 'نعم'))),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _buildSectionHeader(Icons.lock, 'معلومات تخص الحساب'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildTextField('اسم المستخدم :', _usernameController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildTextField('كلمة السر :', _passwordController, isPassword: true)),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _buildSectionHeader(Icons.image, 'الصورة'),
                      const SizedBox(height: 16),
                      _buildPhotoUploadPlaceholder(),
                      const SizedBox(height: 32),
                      _buildSectionHeader(Icons.description, 'السيرة الذاتية'),
                      const SizedBox(height: 16),
                      _buildCVUploadPlaceholder(),
                    ],
                  ),
                ),
              ),
            ),
            _buildDialogFooter(),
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
            widget.teacher == null ? 'إضافة' : 'تعديل',
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: AppTheme.primaryTeal.withOpacity(0.05),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryTeal, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isPassword = false, bool isDate = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          readOnly: isDate,
          onTap: isDate ? () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1950),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              controller.text = "${date.year}-${date.month}-${date.day}";
            }
          } : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildCircleSelector() {
    final provider = context.watch<CircleProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('الحلقات :', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: const Text('اختر الحلقات'),
              items: provider.circles.map((c) {
                return DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Checkbox(
                        value: _selectedCircleIds.contains(c.id),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) _selectedCircleIds.add(c.id);
                            else _selectedCircleIds.remove(c.id);
                          });
                        },
                      ),
                      Text(c.name),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (_) {},
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoUploadPlaceholder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('صورة :', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          height: 100,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('لم تقم برفع أي صورة :'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
                child: const Text('اختر صورة :'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCVUploadPlaceholder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('الملف :', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          height: 60,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(child: Text('اسحب وأفلت الملف هنا أو انقر للاختيار')),
        ),
      ],
    );
  }

  Widget _buildDialogFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
      ),
      child: Center(
        child: SizedBox(
          width: 120,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveTeacher,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
            child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('إضافة'),
          ),
        ),
      ),
    );
  }

  Future<void> _saveTeacher() async {
    if (!_formKey.currentState!.validate()) return;
    
    // We don't even need the spinner for demo, but let's keep it brief
    setState(() => _isLoading = true);
    
    final provider = context.read<CircleProvider>();
    final authProvider = context.read<AuthProvider>();
    
    final teacher = Teacher(
      id: widget.teacher?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      familyName: _familyNameController.text,
      nameEn: _nameEnController.text,
      familyNameEn: _familyNameEnController.text,
      gender: _gender,
      phone: _phoneController.text,
      email: _emailController.text,
      circleIds: _selectedCircleIds,
      isMarried: _isMarried,
      birthDate: _birthDateController.text,
      address: _addressController.text,
      job: _jobController.text,
      qualification: _qualificationController.text,
      ijazas: _ijazasController.text,
      showOnWebsite: _showOnWebsite,
      username: _usernameController.text,
    );

    try {
      if (widget.teacher == null) {
        // 1. Create Teacher Account in 'users' collection for login
        await authProvider.createTeacherAccount(
          username: teacher.username,
          password: _passwordController.text,
          name: '${teacher.name} ${teacher.familyName}',
          teacherId: teacher.id,
        );
        
        // 2. Add Teacher details to 'teachers' collection
        await provider.addTeacher(teacher);
      } else {
        // Update existing teacher
        await provider.updateTeacher(teacher);
        
        // Also update name in 'users' collection if needed
        // (Simplified for now, just updating teacher details)
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.teacher == null ? 'تم إضافة المعلم وتفعيل حسابه بنجاح' : 'تم تحديث بيانات المعلم بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error in save flow: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء الحفظ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
