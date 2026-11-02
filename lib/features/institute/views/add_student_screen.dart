import 'package:flutter/material.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final InstituteApiService _apiService = InstituteApiService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _rollController = TextEditingController();
  final _cgpaController = TextEditingController();
  final _passingYearController = TextEditingController();

  List<AcademicDepartment> _departments = [];
  List<AcademicCourse> _courses = [];
  List<AcademicBatch> _batches = [];

  String? _selectedDeptId;
  String? _selectedCourseId;
  String? _selectedBatchId;
  String _placementStatus = 'Eligible';
  bool _isLoadingDropdowns = true;
  bool _isSubmitting = false;

  final List<String> _placementStatuses = ['Eligible', 'Placed', 'Onboarded', 'Not Eligible'];

  @override
  void initState() {
    super.initState();
    _loadAcademicOptions();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _rollController.dispose();
    _cgpaController.dispose();
    _passingYearController.dispose();
    super.dispose();
  }

  Future<void> _loadAcademicOptions() async {
    final depts = await _apiService.getDepartments();
    final courses = await _apiService.getCourses();
    final batches = await _apiService.getBatches();

    if (mounted) {
      setState(() {
        _departments = depts;
        _courses = courses;
        _batches = batches;
        _isLoadingDropdowns = false;
        if (depts.isNotEmpty) _selectedDeptId = depts.first.id;
        if (courses.isNotEmpty) _selectedCourseId = courses.first.id;
        if (batches.isNotEmpty) _selectedBatchId = batches.first.id;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final payload = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'roll_no': _rollController.text.trim(),
      'department_id': _selectedDeptId ?? '',
      'course_id': _selectedCourseId ?? '',
      'batch_id': _selectedBatchId ?? '',
      'cgpa': _cgpaController.text.trim(),
      'passing_year': _passingYearController.text.trim(),
      'placement_status': _placementStatus,
    };

    final result = await _apiService.addStudent(payload);

    if (mounted) {
      setState(() => _isSubmitting = false);
      final isSuccess = result['status'] == true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? (isSuccess ? 'Student added successfully!' : 'Failed to add student')),
          backgroundColor: isSuccess ? const Color(0xFF0B537D) : const Color(0xFFEF4444),
        ),
      );

      if (isSuccess) {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Register Student',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildSectionCard(
                title: 'Student Details',
                icon: Icons.person_outline,
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Full Name *',
                    hint: 'e.g. Rahul Verma',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter name' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _emailController,
                          label: 'Email Address *',
                          hint: 'e.g. rahul@college.edu',
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@')) ? 'Valid email required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _phoneController,
                          label: 'Mobile Number *',
                          hint: 'e.g. 9876543210',
                          keyboardType: TextInputType.phone,
                          validator: (v) => (v == null || v.trim().length < 10) ? '10 digits required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _rollController,
                    label: 'Roll / Enrollment No. *',
                    hint: 'e.g. 24CS101',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter roll number' : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _buildSectionCard(
                title: 'Academic Allocation',
                icon: Icons.account_balance_outlined,
                children: [
                  if (_isLoadingDropdowns)
                    const LinearProgressIndicator(color: Color(0xFF0B537D))
                  else ...[
                    // Department
                    if (_departments.isNotEmpty) ...[
                      const Text('Department *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                      const SizedBox(height: 6),
                      _buildDropdown<String>(
                        value: _selectedDeptId,
                        items: _departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                        onChanged: (val) => setState(() => _selectedDeptId = val),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Course
                    if (_courses.isNotEmpty) ...[
                      const Text('Course *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                      const SizedBox(height: 6),
                      _buildDropdown<String>(
                        value: _selectedCourseId,
                        items: _courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                        onChanged: (val) => setState(() => _selectedCourseId = val),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Batch
                    if (_batches.isNotEmpty) ...[
                      const Text('Batch *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                      const SizedBox(height: 6),
                      _buildDropdown<String>(
                        value: _selectedBatchId,
                        items: _batches.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                        onChanged: (val) => setState(() => _selectedBatchId = val),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _cgpaController,
                          label: 'CGPA / Percentage',
                          hint: 'e.g. 8.5',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _passingYearController,
                          label: 'Passing Year',
                          hint: 'e.g. 2026',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Placement Status Chips
                  const Text('Placement Eligibility Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _placementStatuses.map((status) {
                      final isSelected = _placementStatus == status;
                      return ChoiceChip(
                        label: Text(status),
                        selected: isSelected,
                        selectedColor: const Color(0xFF0B537D),
                        backgroundColor: const Color(0xFFF1F5F9),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF334155),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => _placementStatus = status);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B537D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Register Student',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF0B537D)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFF1F5F9)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
            filled: true,
            fillColor: const Color(0xFFF1F5F9),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

