import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class AddStudentScreen extends StatefulWidget {
  final InstituteStudent? student;

  const AddStudentScreen({super.key, this.student});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final InstituteApiService _apiService = InstituteApiService();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _rollController;
  late final TextEditingController _cgpaController;
  late final TextEditingController _passingYearController;
  late final TextEditingController _dobController;
  late final TextEditingController _locationController;
  late final TextEditingController _skillsController;

  List<AcademicDepartment> _departments = [];
  List<AcademicCourse> _courses = [];
  List<AcademicBatch> _batches = [];

  String? _selectedDeptId;
  String? _selectedCourseId;
  String? _selectedBatchId;
  String _gender = 'male';
  String _status = 'enrolled';
  String _accountStatus = 'active';
  bool _isLoadingDropdowns = true;
  bool _isSubmitting = false;

  bool get _isEdit => widget.student != null;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _nameController = TextEditingController(text: s?.name ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');
    _phoneController = TextEditingController(text: s?.phone ?? '');
    _rollController = TextEditingController(text: s?.rollNo ?? '');
    _cgpaController = TextEditingController(text: s?.cgpa ?? '');
    _passingYearController = TextEditingController(text: s?.passingYear ?? '');
    _dobController = TextEditingController(text: s?.dob ?? '');
    _locationController = TextEditingController(text: s?.location ?? '');
    _skillsController = TextEditingController(text: s?.skills ?? '');

    if (s != null) {
      if (s.gender.isNotEmpty) _gender = s.gender.toLowerCase();
      if (s.status.isNotEmpty) _status = s.status.toLowerCase();
      if (s.accountStatus.isNotEmpty) _accountStatus = s.accountStatus.toLowerCase();
    }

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
    _dobController.dispose();
    _locationController.dispose();
    _skillsController.dispose();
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

        final s = widget.student;
        if (s != null) {
          if (s.courseId.isNotEmpty && courses.any((c) => c.id == s.courseId)) {
            _selectedCourseId = s.courseId;
          }
          if (s.batchId.isNotEmpty && batches.any((b) => b.id == s.batchId)) {
            _selectedBatchId = s.batchId;
          }
          if (depts.isNotEmpty && s.department.isNotEmpty) {
            final match = depts.firstWhere((d) => d.name == s.department || d.id == s.department, orElse: () => depts.first);
            _selectedDeptId = match.id;
          }
        }

        _selectedDeptId ??= depts.isNotEmpty ? depts.first.id : null;
        _selectedCourseId ??= courses.isNotEmpty ? courses.first.id : null;
        _selectedBatchId ??= batches.isNotEmpty ? batches.first.id : null;
      });
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = _dobController.text.trim().isNotEmpty
        ? DateTime.tryParse(_dobController.text.trim()) ?? DateTime(now.year - 20)
        : DateTime(now.year - 20);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1960),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _dobController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCourseId == null || _selectedCourseId!.isEmpty) {
      TopSnackBar.showError(context, message: 'Please select a course');
      return;
    }
    if (_selectedBatchId == null || _selectedBatchId!.isEmpty) {
      TopSnackBar.showError(context, message: 'Please select an academic batch');
      return;
    }

    setState(() => _isSubmitting = true);

    final Map<String, dynamic> payload = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'enrollment_number': _rollController.text.trim(),
      'roll_no': _rollController.text.trim(),
      'course_id': int.tryParse(_selectedCourseId!) ?? _selectedCourseId,
      'batch_id': int.tryParse(_selectedBatchId!) ?? _selectedBatchId,
      'gender': _gender.toLowerCase(),
      'dob': _dobController.text.trim(),
      'location': _locationController.text.trim(),
      'skills': _skillsController.text.trim(),
      'cgpa': _cgpaController.text.trim(),
      'graduation_year': int.tryParse(_passingYearController.text.trim()),
      'status': _status.toLowerCase(),
      'user_status': _accountStatus.toLowerCase(),
      'account_status': _accountStatus.toLowerCase(),
    };

    final Map<String, dynamic> result;
    if (_isEdit) {
      payload['student_id'] = int.tryParse(widget.student!.id) ?? widget.student!.id;
      result = await _apiService.updateStudent(payload);
    } else {
      if (_selectedDeptId != null) payload['department_id'] = _selectedDeptId;
      result = await _apiService.addStudent(payload);
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
      final isSuccess = result['status'] == true || result['success'] == true;

      if (isSuccess) {
        TopSnackBar.showSuccess(
          context,
          message: _isEdit ? 'Student updated successfully!' : 'Student added successfully!',
        );
        Navigator.of(context).pop(true);
      } else {
        TopSnackBar.showError(
          context,
          message: result['message'] ?? 'Failed to save student',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Student' : 'Register Student',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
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
                title: 'Basic Information',
                icon: Icons.person_outline,
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Full Name *',
                    hint: 'e.g. Rahul Sharma',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter name' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _phoneController,
                          label: 'Mobile Number *',
                          hint: 'e.g. 9876543210',
                          keyboardType: TextInputType.phone,
                          validator: (v) => (v == null || v.trim().length < 10) ? '10 digits required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _emailController,
                          label: 'Email Address',
                          hint: 'e.g. student@college.edu',
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _rollController,
                          label: 'Enrollment / Roll No',
                          hint: 'e.g. 24CS101',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Gender', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _gender,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF1F5F9),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'male', child: Text('Male')),
                                DropdownMenuItem(value: 'female', child: Text('Female')),
                                DropdownMenuItem(value: 'other', child: Text('Other')),
                              ],
                              onChanged: (val) => setState(() => _gender = val ?? 'male'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _pickDob,
                          child: IgnorePointer(
                            child: _buildTextField(
                              controller: _dobController,
                              label: 'Date of Birth (YYYY-MM-DD)',
                              hint: 'Select DOB',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _locationController,
                          label: 'Location / City',
                          hint: 'e.g. Delhi, Jaipur',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                title: 'Academic Allocation',
                icon: Icons.school_outlined,
                children: [
                  if (_isLoadingDropdowns)
                    const LinearProgressIndicator(color: Color(0xFF5C9A24))
                  else ...[
                    if (_departments.isNotEmpty) ...[
                      const Text('Department', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedDeptId,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                        items: _departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                        onChanged: (val) => setState(() => _selectedDeptId = val),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_courses.isNotEmpty) ...[
                      const Text('Course *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCourseId,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                        items: _courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                        onChanged: (val) => setState(() => _selectedCourseId = val),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_batches.isNotEmpty) ...[
                      const Text('Batch *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedBatchId,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                        items: _batches.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                        onChanged: (val) => setState(() => _selectedBatchId = val),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _cgpaController,
                            label: 'CGPA / Percentage',
                            hint: 'e.g. 8.2',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _passingYearController,
                            label: 'Graduation Year',
                            hint: 'e.g. 2026',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Academic Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _status,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: const Color(0xFFF1F5F9),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'enrolled', child: Text('Enrolled')),
                                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
                                  DropdownMenuItem(value: 'dropped', child: Text('Dropped')),
                                ],
                                onChanged: (val) => setState(() => _status = val ?? 'enrolled'),
                              ),
                            ],
                          ),
                        ),
                        if (_isEdit) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Account Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _accountStatus,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: const Color(0xFFF1F5F9),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                  ),
                                  items: const [
                                    DropdownMenuItem(value: 'active', child: Text('Active')),
                                    DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                                  ],
                                  onChanged: (val) => setState(() => _accountStatus = val ?? 'active'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _skillsController,
                      label: 'Skills / Technical Stack',
                      hint: 'e.g. Flutter, Dart, React, SQL',
                      maxLines: 2,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5C9A24),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 1,
                  ),
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          _isEdit ? 'Update Student Details' : 'Register Student',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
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
              Icon(icon, size: 18, color: const Color(0xFF5C9A24)),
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
