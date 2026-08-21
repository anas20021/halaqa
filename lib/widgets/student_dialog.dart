import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:halaqa/models/student.dart';
import 'package:halaqa/models/circle.dart';
import 'package:halaqa/providers/student_provider.dart';
import 'package:halaqa/providers/circle_provider.dart';
import 'package:halaqa/providers/auth_provider.dart';
import 'package:halaqa/theme/app_theme.dart';

class StudentDialog extends StatefulWidget {
  final Student? student;

  const StudentDialog({super.key, this.student});

  @override
  State<StudentDialog> createState() => _StudentDialogState();
}

class _StudentDialogState extends State<StudentDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _phoneController;
  late TextEditingController _hifzLevelController;
  
  String? _selectedCircleId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _nameController = TextEditingController(text: s?.name);
    _ageController = TextEditingController(text: s?.age.toString());
    _phoneController = TextEditingController(text: s?.phone);
    _hifzLevelController = TextEditingController(text: s?.hifzLevel);
    _selectedCircleId = s?.circleId;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.student == null ? 'إضافة طالب جديد' : 'تعديل بيانات الطالب',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),
              _buildTextField('الاسم الكامل :', _nameController),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField('العمر :', _ageController, isNumber: true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField('رقم الهاتف (ولي الأمر) :', _phoneController)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildCircleSelector()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField('مستوى الحفظ :', _hifzLevelController)),
                ],
              ),
              const SizedBox(height: 32),
              Center(
                child: SizedBox(
                  width: 200,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveStudent,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
                    child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white) 
                      : Text(widget.student == null ? 'إضافة' : 'حفظ التعديلات'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          validator: (val) => val == null || val.isEmpty ? 'هذا الحقل مطلوب' : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildCircleSelector() {
    final circleProvider = context.watch<CircleProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('الحلقة :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCircleId,
          hint: const Text('اختر الحلقة'),
          items: circleProvider.circles.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
          onChanged: (val) => setState(() => _selectedCircleId = val),
          validator: (val) => val == null ? 'يرجى اختيار الحلقة' : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final provider = context.read<StudentProvider>();

    final student = Student(
      id: widget.student?.id ?? '',
      name: _nameController.text,
      age: int.tryParse(_ageController.text) ?? 0,
      phone: _phoneController.text,
      circleId: _selectedCircleId!,
      hifzLevel: _hifzLevelController.text,
      points: widget.student?.points ?? 0,
      totalHifz: widget.student?.totalHifz ?? 0,
      totalRevision: widget.student?.totalRevision ?? 0,
    );

    try {
      if (widget.student == null) {
        await provider.addStudent(student);
      } else {
        await provider.updateStudent(student);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.student == null ? 'تم إضافة الطالب بنجاح' : 'تم تحديث بيانات الطالب بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
