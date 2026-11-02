import 'package:flutter/material.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final RecruiterApiService _apiService = RecruiterApiService();

  // Controllers
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _minSalaryController = TextEditingController();
  final _maxSalaryController = TextEditingController();
  final _expYearsController = TextEditingController();
  final _locationController = TextEditingController();
  final _vacanciesController = TextEditingController(text: '1');
  final _skillsController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _phoneController = TextEditingController();

  // Selections
  String _jobType = 'Full-Time';
  String? _selectedSectorId;
  String? _selectedSectorName;
  DateTime? _closingDate;
  bool _isSubmitting = false;
  bool _isLoadingCategories = true;
  List<RecruiterJobCategory> _categories = [];

  final List<String> _jobTypes = [
    'Full-Time',
    'Part-Time',
    'Contract',
    'Internship',
    'Remote',
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _minSalaryController.dispose();
    _maxSalaryController.dispose();
    _expYearsController.dispose();
    _locationController.dispose();
    _vacanciesController.dispose();
    _skillsController.dispose();
    _contactPersonController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final list = await _apiService.getJobCategories();
    if (mounted) {
      setState(() {
        _categories = list;
        _isLoadingCategories = false;
        if (list.isNotEmpty) {
          _selectedSectorId = list.first.id;
          _selectedSectorName = list.first.name;
        }
      });
    }
  }

  Future<void> _selectClosingDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _closingDate = picked);
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final payload = {
      'job_title': _titleController.text.trim(),
      'job_sector_id': _selectedSectorId ?? '',
      'job_sector': _selectedSectorName ?? '',
      'job_type': _jobType,
      'job_description': _descController.text.trim(),
      'min_salary': _minSalaryController.text.trim(),
      'max_salary': _maxSalaryController.text.trim(),
      'experience_years': _expYearsController.text.trim(),
      'location': _locationController.text.trim(),
      'no_of_vacancies': _vacanciesController.text.trim(),
      'required_skills': _skillsController.text.trim(),
      'closing_date': _closingDate != null
          ? '${_closingDate!.year}-${_closingDate!.month.toString().padLeft(2, '0')}-${_closingDate!.day.toString().padLeft(2, '0')}'
          : '',
      'contact_person': _contactPersonController.text.trim(),
      'phone': _phoneController.text.trim(),
    };

    final result = await _apiService.postJob(payload);

    if (mounted) {
      setState(() => _isSubmitting = false);
      final isSuccess = result['status'] == true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? (isSuccess ? 'Job posted successfully!' : 'Failed to post job')),
          backgroundColor: isSuccess ? const Color(0xFF5C9A24) : const Color(0xFFEF4444),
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
          'Post a New Job',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionCard(
                title: 'Basic Information',
                icon: Icons.info_outline,
                children: [
                  _buildTextField(
                    controller: _titleController,
                    label: 'Job Title *',
                    hint: 'e.g. Senior Flutter Developer',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter job title' : null,
                  ),
                  const SizedBox(height: 14),

                  // Sector / Category Dropdown
                  const Text('Industry / Sector *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                  const SizedBox(height: 6),
                  _isLoadingCategories
                      ? const LinearProgressIndicator(color: Color(0xFF5C9A24))
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _selectedSectorId,
                              hint: const Text('Select Sector'),
                              items: _categories.map((cat) {
                                return DropdownMenuItem<String>(
                                  value: cat.id,
                                  child: Text(cat.name, style: const TextStyle(fontSize: 14)),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  final match = _categories.firstWhere((c) => c.id == val);
                                  setState(() {
                                    _selectedSectorId = val;
                                    _selectedSectorName = match.name;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                  const SizedBox(height: 14),

                  // Job Type Chips
                  const Text('Employment Type *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _jobTypes.map((type) {
                      final isSelected = _jobType == type;
                      return ChoiceChip(
                        label: Text(type),
                        selected: isSelected,
                        selectedColor: const Color(0xFF5C9A24),
                        backgroundColor: const Color(0xFFF1F5F9),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF334155),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => _jobType = type);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _buildSectionCard(
                title: 'Compensation & Requirements',
                icon: Icons.currency_rupee,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _minSalaryController,
                          label: 'Min Salary (₹)',
                          hint: 'e.g. 300000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _maxSalaryController,
                          label: 'Max Salary (₹)',
                          hint: 'e.g. 600000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _expYearsController,
                          label: 'Experience (Years)',
                          hint: 'e.g. 2',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _vacanciesController,
                          label: 'No. of Openings *',
                          hint: 'e.g. 5',
                          keyboardType: TextInputType.number,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _locationController,
                    label: 'Job Location / City *',
                    hint: 'e.g. Bangalore, Noida, or Remote',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter location' : null,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _skillsController,
                    label: 'Required Skills (comma-separated) *',
                    hint: 'e.g. Flutter, Dart, REST API, Git',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter required skills' : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _buildSectionCard(
                title: 'Role Description & Timeline',
                icon: Icons.description_outlined,
                children: [
                  _buildTextField(
                    controller: _descController,
                    label: 'Job Description *',
                    hint: 'Detail the roles, responsibilities, and perks...',
                    maxLines: 5,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter job description' : null,
                  ),
                  const SizedBox(height: 14),

                  // Closing Date
                  const Text('Application Deadline', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _selectClosingDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _closingDate == null
                                ? 'Select closing date (optional)'
                                : '${_closingDate!.day}/${_closingDate!.month}/${_closingDate!.year}',
                            style: TextStyle(
                              fontSize: 13,
                              color: _closingDate == null ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
                            ),
                          ),
                          const Icon(Icons.calendar_today, size: 18, color: Color(0xFF5C9A24)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _contactPersonController,
                          label: 'HR / Contact Person',
                          hint: 'e.g. Neha Sharma',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _phoneController,
                          label: 'Contact Number',
                          hint: 'e.g. 9876543210',
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                    ],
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
                    backgroundColor: const Color(0xFF5C9A24),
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
                          'Publish Job Opening',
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

