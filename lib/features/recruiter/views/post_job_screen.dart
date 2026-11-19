import 'package:flutter/material.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class PostJobScreen extends StatefulWidget {
  final RecruiterJob? job;

  const PostJobScreen({super.key, this.job});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  static const _green = Color(0xFF5C9A24);
  static const _red = Color(0xFFEF4444);

  final _formKey = GlobalKey<FormState>();
  final RecruiterApiService _apiService = RecruiterApiService();

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _minSalaryController = TextEditingController();
  final _maxSalaryController = TextEditingController();
  final _expYearsController = TextEditingController();
  final _expMonthsController = TextEditingController();
  final _locationController = TextEditingController();
  final _vacanciesController = TextEditingController(text: '1');
  final _skillsController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _phoneController = TextEditingController();
  final _additionalContactController = TextEditingController();

  String _jobType = 'full_time';
  String _status = 'open';
  String? _selectedSectorId;
  String? _selectedSectorName;
  DateTime? _closingDate;
  bool _isSubmitting = false;
  bool _isLoading = true;
  List<RecruiterJobCategory> _categories = [];
  RecruiterJob? _job;

  bool get _isEdit => widget.job != null;

  static const Map<String, String> _jobTypes = {
    'full_time': 'Full-time',
    'part_time': 'Part-time',
    'contract': 'Contract',
    'internship': 'Internship',
  };

  static const Map<String, String> _statuses = {
    'open': 'Open',
    'paused': 'Paused',
    'closed': 'Closed',
  };

  @override
  void initState() {
    super.initState();
    _job = widget.job;
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _descController,
      _minSalaryController,
      _maxSalaryController,
      _expYearsController,
      _expMonthsController,
      _locationController,
      _vacanciesController,
      _skillsController,
      _contactPersonController,
      _phoneController,
      _additionalContactController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final categoriesFuture = _apiService.getJobCategories();
    RecruiterJobDetail? detail;
    if (_isEdit) {
      detail = await _apiService.getJobDetail(widget.job!.id);
    }
    final list = await categoriesFuture;
    if (!mounted) return;

    final job = detail?.job ?? _job;
    setState(() {
      _categories = list.where((c) => c.name.trim().isNotEmpty).toList();
      if (job != null) {
        _job = job;
        _fillFrom(job);
      } else if (_categories.isNotEmpty) {
        _selectedSectorId = _categories.first.id;
        _selectedSectorName = _categories.first.name;
      }
      _isLoading = false;
    });
  }

  void _fillFrom(RecruiterJob job) {
    _titleController.text = job.jobTitle == 'Untitled job' ? '' : job.jobTitle;
    _descController.text = job.jobDescription;
    _minSalaryController.text = job.minSalary;
    _maxSalaryController.text = job.maxSalary;
    _locationController.text = job.location;
    _vacanciesController.text = job.vacancies;
    _skillsController.text = job.skills.join(', ');
    _contactPersonController.text = job.contactPerson;
    _phoneController.text = job.contactPhone;
    _additionalContactController.text = job.additionalContact;

    final exp = _parseExperience(job.experience);
    _expYearsController.text = exp.$1;
    _expMonthsController.text = exp.$2;

    final type = job.jobType.toLowerCase().replaceAll('-', '_').replaceAll(' ', '_');
    _jobType = _jobTypes.containsKey(type) ? type : 'full_time';
    _status = _statuses.containsKey(job.status) ? job.status : 'open';
    _closingDate = DateTime.tryParse(job.closingDateOnly);

    RecruiterJobCategory? match;
    for (final c in _categories) {
      if ((job.jobSectorId.isNotEmpty && c.id == job.jobSectorId) ||
          (job.jobSector.isNotEmpty && c.name.toLowerCase() == job.jobSector.toLowerCase())) {
        match = c;
        break;
      }
    }
    if (match == null && job.jobSector.isNotEmpty) {
      match = RecruiterJobCategory(id: job.jobSectorId.isEmpty ? 'current' : job.jobSectorId, name: job.jobSector);
      _categories = [match, ..._categories];
    }
    if (match != null) {
      _selectedSectorId = match.id;
      _selectedSectorName = match.name;
    } else if (_categories.isNotEmpty) {
      _selectedSectorId = _categories.first.id;
      _selectedSectorName = _categories.first.name;
    }
  }

  (String, String) _parseExperience(String raw) {
    final s = raw.toLowerCase();
    if (s.isEmpty) return ('', '');
    final y = RegExp(r'(\d+)\s*(year|yr)').firstMatch(s)?.group(1);
    final m = RegExp(r'(\d+)\s*month').firstMatch(s)?.group(1);
    if (y == null && m == null) {
      final n = RegExp(r'\d+').firstMatch(s)?.group(0);
      return (n ?? '', '');
    }
    return (y ?? '0', m ?? '0');
  }

  String _formatExperience() {
    final y = int.tryParse(_expYearsController.text.trim()) ?? 0;
    final m = int.tryParse(_expMonthsController.text.trim()) ?? 0;
    if (y == 0 && m == 0) return '';
    return '$y ${y == 1 ? 'Year' : 'Years'} $m ${m == 1 ? 'Month' : 'Months'}';
  }

  String _dateParam(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _selectClosingDate() async {
    final now = DateTime.now();
    final initial = _closingDate != null && _closingDate!.isAfter(now) ? _closingDate! : now.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _closingDate = picked);
    }
  }

  void _toast(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: ok ? _green : _red),
    );
  }

  void _showAddCategoryDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Add New Category',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Enter new category name',
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: Color(0xFF5C9A24), width: 1.5),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) return;
                final exists = _categories.any(
                  (c) => c.name.trim().toLowerCase() == name.toLowerCase(),
                );
                if (exists) {
                  _toast('Category "$name" already exists', false);
                  return;
                }
                final newId = 'new_${DateTime.now().millisecondsSinceEpoch}';
                final newCat = RecruiterJobCategory(id: newId, name: name);
                setState(() {
                  _categories.add(newCat);
                  _selectedSectorId = newId;
                  _selectedSectorName = name;
                });
                Navigator.pop(ctx);
                _toast('Category "$name" added successfully', true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if ((_selectedSectorName ?? '').trim().isEmpty) {
      _toast('Please select an industry / sector', false);
      return;
    }
    if (_closingDate == null) {
      _toast('Please select the application deadline', false);
      return;
    }
    final minSal = int.tryParse(_minSalaryController.text.trim()) ?? 0;
    final maxSal = int.tryParse(_maxSalaryController.text.trim()) ?? 0;
    if (minSal > 0 && maxSal > 0 && minSal > maxSal) {
      _toast('Min salary cannot be more than max salary', false);
      return;
    }

    setState(() => _isSubmitting = true);

    final categoryId = int.tryParse(_selectedSectorId ?? '');
    final payload = <String, dynamic>{
      'title': _titleController.text.trim(),
      if (categoryId != null && !(_selectedSectorId ?? '').startsWith('new_')) 'category_id': categoryId,
      'category_name': _selectedSectorName ?? '',
      'description': _descController.text.trim(),
      'location': _locationController.text.trim(),
      'skills_required': _skillsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .join(', '),
      'salary_min': minSal,
      'salary_max': maxSal,
      'job_type': _jobType,
      'experience_required': _formatExperience(),
      'application_deadline': _dateParam(_closingDate!),
      'person_name': _contactPersonController.text.trim(),
      'phone': _phoneController.text.trim(),
      'additional_contact': _additionalContactController.text.trim(),
      'is_remote': 0,
      'no_of_vacancies': int.tryParse(_vacanciesController.text.trim()) ?? 1,
      'status': _status,
    };

    final wasApproved = _isEdit && (_job?.adminAction == 'approved');
    if (wasApproved) payload['admin_action'] = 'pending';

    final result = _isEdit
        ? await _apiService.updateJob(widget.job!.id, payload)
        : await _apiService.postJob(payload);

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    final ok = result['status'] == true || result['success'] == true;
    final fallback = _isEdit
        ? (wasApproved ? 'Job updated. It will go live again after admin approval.' : 'Job updated successfully')
        : 'Job posted. It will go live after admin approval.';
    _toast(ok ? (result['message']?.toString() ?? fallback) : (result['message']?.toString() ?? 'Something went wrong'), ok);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Job' : 'Post a New Job',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _green))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isEdit && _job?.adminAction == 'approved')
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFED7AA)),
                        ),
                        child: const Text(
                          'This job is live. Saving changes sends it back to admin for approval.',
                          style: TextStyle(fontSize: 12.5, color: Color(0xFF9A3412)),
                        ),
                      ),
                    _buildSectionCard(
                      title: 'Basic Information',
                      icon: Icons.info_outline,
                      children: [
                        _buildTextField(
                          controller: _titleController,
                          label: 'Job Title *',
                          hint: 'e.g. Electrician, CNC Operator',
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter job title' : null,
                        ),
                        const SizedBox(height: 14),
                        _label('Industry / Sector *'),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _dropdown<String>(
                                value: _categories.any((c) => c.id == _selectedSectorId) ? _selectedSectorId : null,
                                hint: 'Select sector',
                                items: _categories
                                    .map((cat) => DropdownMenuItem<String>(
                                          value: cat.id,
                                          child: Text(cat.name, style: const TextStyle(fontSize: 14)),
                                        ))
                                    .toList(),
                                onChanged: (val) {
                                  if (val == null) return;
                                  final match = _categories.firstWhere((c) => c.id == val);
                                  setState(() {
                                    _selectedSectorId = val;
                                    _selectedSectorName = match.name;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _showAddCategoryDialog,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  '+ Add',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _label('Employment Type *'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _jobTypes.entries.map((e) {
                            final isSelected = _jobType == e.key;
                            return ChoiceChip(
                              label: Text(e.value),
                              selected: isSelected,
                              selectedColor: _green,
                              backgroundColor: const Color(0xFFF1F5F9),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF334155),
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                              onSelected: (selected) {
                                if (selected) setState(() => _jobType = e.key);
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
                                label: 'Min Salary (₹/month) *',
                                hint: 'e.g. 15000',
                                keyboardType: TextInputType.number,
                                validator: (v) => (int.tryParse(v?.trim() ?? '') ?? 0) <= 0 ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _maxSalaryController,
                                label: 'Max Salary (₹/month) *',
                                hint: 'e.g. 25000',
                                keyboardType: TextInputType.number,
                                validator: (v) => (int.tryParse(v?.trim() ?? '') ?? 0) <= 0 ? 'Required' : null,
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
                                controller: _expMonthsController,
                                label: 'Experience (Months)',
                                hint: '0 - 11',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final m = int.tryParse(v?.trim() ?? '');
                                  if (m != null && m > 11) return '0 to 11';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildTextField(
                          controller: _vacanciesController,
                          label: 'No. of Openings *',
                          hint: 'e.g. 5',
                          keyboardType: TextInputType.number,
                          validator: (v) => (int.tryParse(v?.trim() ?? '') ?? 0) <= 0 ? 'Enter at least 1' : null,
                        ),
                        const SizedBox(height: 14),
                        _buildTextField(
                          controller: _locationController,
                          label: 'Job Location / City *',
                          hint: 'e.g. Pune, Indore',
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter location' : null,
                        ),
                        const SizedBox(height: 14),
                        _buildTextField(
                          controller: _skillsController,
                          label: 'Required Skills (comma-separated) *',
                          hint: 'e.g. Wiring, Panel Fitting, Safety',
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
                          hint: 'Roles, responsibilities and perks...',
                          maxLines: 5,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter job description' : null,
                        ),
                        const SizedBox(height: 14),
                        _label('Application Deadline *'),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _selectClosingDate,
                          borderRadius: BorderRadius.circular(10),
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
                                      ? 'Select closing date'
                                      : '${_closingDate!.day}/${_closingDate!.month}/${_closingDate!.year}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _closingDate == null ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
                                  ),
                                ),
                                const Icon(Icons.calendar_today, size: 18, color: _green),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _label('Vacancy Status *'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _statuses.entries.map((e) {
                            final sel = _status == e.key;
                            return ChoiceChip(
                              label: Text(e.value),
                              selected: sel,
                              selectedColor: _green,
                              backgroundColor: const Color(0xFFF1F5F9),
                              labelStyle: TextStyle(
                                color: sel ? Colors.white : const Color(0xFF334155),
                                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                              onSelected: (s) {
                                if (s) setState(() => _status = e.key);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      title: 'Contact Details',
                      icon: Icons.contact_phone_outlined,
                      children: [
                        _buildTextField(
                          controller: _contactPersonController,
                          label: 'HR / Contact Person *',
                          hint: 'e.g. Neha Sharma',
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter contact person' : null,
                        ),
                        const SizedBox(height: 14),
                        _buildTextField(
                          controller: _phoneController,
                          label: 'Contact Number *',
                          hint: '10-digit mobile number',
                          keyboardType: TextInputType.phone,
                          validator: (v) {
                            final t = v?.trim() ?? '';
                            if (!RegExp(r'^[0-9]{10}$').hasMatch(t)) return 'Enter a valid 10-digit number';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildTextField(
                          controller: _additionalContactController,
                          label: 'Additional Contact',
                          hint: 'Email or alternate number (optional)',
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _green,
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
                            : Text(
                                _isEdit ? 'Save Changes' : 'Publish Job Opening',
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

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
      );

  Widget _dropdown<T>({
    required T? value,
    required String hint,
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
          hint: Text(hint),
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
              Icon(icon, size: 18, color: _green),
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
        _label(label),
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
