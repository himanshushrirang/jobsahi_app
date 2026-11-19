import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../services/institute_api_service.dart';

class RequestCampusDriveScreen extends StatefulWidget {
  final Map<String, dynamic>? initialDrive;

  const RequestCampusDriveScreen({super.key, this.initialDrive});

  @override
  State<RequestCampusDriveScreen> createState() => _RequestCampusDriveScreenState();
}

class _RequestCampusDriveScreenState extends State<RequestCampusDriveScreen> {
  final _formKey = GlobalKey<FormState>();
  final InstituteApiService _apiService = InstituteApiService();

  late final TextEditingController _titleController;
  late final TextEditingController _requirementController;
  late final TextEditingController _eligibilityController;
  late final TextEditingController _cityController;
  late final TextEditingController _venueController;
  late final TextEditingController _contactPersonController;
  late final TextEditingController _contactPhoneController;
  late final TextEditingController _notesController;

  DateTime? _preferredDate;
  bool _isSubmitting = false;

  bool get _isEdit => widget.initialDrive != null;
  String get _driveId => (widget.initialDrive?['id'] ?? widget.initialDrive?['request_id'] ?? '').toString();

  @override
  void initState() {
    super.initState();
    final d = widget.initialDrive;
    _titleController = TextEditingController(text: d?['title'] ?? '');
    _requirementController = TextEditingController(text: d?['notes'] ?? d?['requirement'] ?? '');
    _eligibilityController = TextEditingController(text: d?['eligibility'] ?? '');
    _cityController = TextEditingController(text: d?['city'] ?? '');
    _venueController = TextEditingController(text: d?['venue'] ?? '');
    _contactPersonController = TextEditingController(text: d?['organizer'] ?? d?['contact_person'] ?? '');
    _contactPhoneController = TextEditingController(text: d?['contact_phone'] ?? '');
    _notesController = TextEditingController();

    final dateStr = (d?['preferred_date'] ?? d?['start_date'] ?? '').toString();
    if (dateStr.isNotEmpty) {
      _preferredDate = DateTime.tryParse(dateStr);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _requirementController.dispose();
    _eligibilityController.dispose();
    _cityController.dispose();
    _venueController.dispose();
    _contactPersonController.dispose();
    _contactPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPreferredDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate ?? now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _preferredDate = picked);
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_preferredDate == null) {
      TopSnackBar.showError(context, message: 'Please select a preferred date for the drive');
      return;
    }

    setState(() => _isSubmitting = true);

    final dateStr =
        '${_preferredDate!.year}-${_preferredDate!.month.toString().padLeft(2, '0')}-${_preferredDate!.day.toString().padLeft(2, '0')}';

    final req = _requirementController.text.trim();
    final extra = _notesController.text.trim();
    final combinedNotes = extra.isNotEmpty ? '$req\n\nNotes: $extra' : req;
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Campus Placement Drive';

    final payload = {
      'title': title,
      'requirement': req,
      'notes': combinedNotes,
      'message': combinedNotes,
      'preferred_date': dateStr,
      'start_date': dateStr,
      'city': _cityController.text.trim(),
      'venue': _venueController.text.trim(),
      'eligibility': _eligibilityController.text.trim(),
      'organizer': _contactPersonController.text.trim(),
      'contact_person': _contactPersonController.text.trim(),
      'contact_phone': _contactPhoneController.text.trim(),
      'status': 'pending',
      'drive_status': 'pending',
    };

    final Map<String, dynamic> result;
    if (_isEdit) {
      result = await _apiService.updateCampusDriveRequest(_driveId, payload);
    } else {
      result = await _apiService.requestCampusDrive(payload);
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
      final isSuccess = result['status'] == true || result['success'] == true;

      if (isSuccess) {
        TopSnackBar.showSuccess(
          context,
          message: _isEdit ? 'Campus drive updated!' : 'Campus drive request submitted!',
        );
        Navigator.of(context).pop(true);
      } else {
        TopSnackBar.showError(
          context,
          message: result['message'] ?? 'Failed to submit request',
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
          _isEdit ? 'Edit Campus Drive' : 'Request Campus Drive',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionCard(
                title: 'Drive Requirement',
                icon: Icons.campaign_outlined,
                children: [
                  _buildTextField(
                    controller: _titleController,
                    label: 'Drive Title *',
                    hint: 'e.g. IT & Core Engineering Mega Placement Drive',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter drive title' : null,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _requirementController,
                    label: 'Drive Requirement Description *',
                    hint: 'Describe company profiles, roles needed, or student batches',
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please describe your requirement' : null,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _eligibilityController,
                    label: 'Eligibility Criteria *',
                    hint: 'e.g. B.Tech CSE/IT, MCA, BCA with minimum 60%',
                    maxLines: 2,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter eligibility criteria' : null,
                  ),
                  const SizedBox(height: 14),
                  const Text('Preferred Drive Date *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _pickPreferredDate,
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
                            _preferredDate == null
                                ? 'Select preferred date'
                                : '${_preferredDate!.day}/${_preferredDate!.month}/${_preferredDate!.year}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _preferredDate == null ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
                            ),
                          ),
                          const Icon(Icons.calendar_today, size: 18, color: Color(0xFF5C9A24)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                title: 'Venue & Location',
                icon: Icons.location_on_outlined,
                children: [
                  _buildTextField(
                    controller: _cityController,
                    label: 'City / Region *',
                    hint: 'e.g. Delhi NCR, Bangalore, Pune',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter city' : null,
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _venueController,
                    label: 'Venue / Mode *',
                    hint: 'e.g. College Campus Auditorium & Labs or Hybrid',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter venue' : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                title: 'Placement Officer Contact & Additional Notes',
                icon: Icons.contact_phone_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _contactPersonController,
                          label: 'Contact Person',
                          hint: 'e.g. Prof. Sharma (TPO)',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _contactPhoneController,
                          label: 'Contact Phone',
                          hint: 'e.g. 9876543210',
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _notesController,
                    label: 'Additional Instructions (Optional)',
                    hint: 'e.g. Lab setup, projectors and lodging available for recruiters',
                    maxLines: 2,
                  ),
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
                          _isEdit ? 'Update Campus Drive' : 'Submit Campus Drive Request',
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
