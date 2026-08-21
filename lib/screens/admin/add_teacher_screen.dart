import 'package:flutter/material.dart';
import 'package:halaqa/theme/app_theme.dart';
import 'package:halaqa/services/firestore_service.dart';
import 'package:halaqa/models/teacher.dart';
import 'package:halaqa/models/circle.dart';
import 'package:halaqa/models/student.dart';

class AddTeacherScreen extends StatefulWidget {
  const AddTeacherScreen({super.key});

  @override
  State<AddTeacherScreen> createState() => _AddTeacherScreenState();
}

class _AddTeacherScreenState extends State<AddTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  
  String? _selectedCircleId;
  final List<String> _selectedStudentIds = [];
  bool _isLoading = false;

  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة معلم جديد'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('المعلومات الشخصية'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'يرجى إدخال الاسم' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('معلومات الحساب'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'اسم المستخدم',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'يرجى إدخال اسم المستخدم' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.length < 6 ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : null,
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('التعيين الإداري'),
              const SizedBox(height: 16),
              StreamBuilder<List<Circle>>(
                stream: _firestoreService.getCircles(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  return DropdownButtonFormField<String>(
                    value: _selectedCircleId,
                    decoration: const InputDecoration(
                      labelText: 'الحلقة',
                      border: OutlineInputBorder(),
                    ),
                    items: snapshot.data!.map((circle) {
                      return DropdownMenuItem(
                        value: circle.id,
                        child: Text(circle.name),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedCircleId = val),
                  );
                },
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTeacher,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('حفظ البيانات وإنشاء الحساب'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryTeal,
      ),
    );
  }

  Future<void> _saveTeacher() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. Create User Document in 'users' collection for authentication
      // In a real app, you'd use a cloud function or admin SDK to create the Auth user.
      // Here we simulate it by adding to 'users' and 'teachers' collections.
      
      final teacher = Teacher(
        id: '', // Will be generated by Firestore
        name: _nameController.text,
        familyName: '', // Added familyName
        gender: 'ذكر', // Added gender
        phone: _phoneController.text,
        username: _usernameController.text, // Added username
        circleIds: _selectedCircleId != null ? [_selectedCircleId!] : [],
      );

      // Add to teachers collection
      await _firestoreService.addTeacher(teacher);

      // Add to users collection for login
      await _firestoreService.addUser({
        'name': _nameController.text,
        'username': _usernameController.text,
        'role': 'teacher',
        'email': '${_usernameController.text}@halaqa.com',
        // In a real scenario, password handling would be secure via Auth
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إنشاء حساب المعلم بنجاح')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
