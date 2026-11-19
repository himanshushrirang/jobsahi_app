import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../services/recruiter_api_service.dart';

class EditCompanyProfileScreen extends StatefulWidget {
  const EditCompanyProfileScreen({super.key});

  @override
  State<EditCompanyProfileScreen> createState() => _EditCompanyProfileScreenState();
}

class _EditCompanyProfileScreenState extends State<EditCompanyProfileScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _gstPanController = TextEditingController();

  String _selectedIndustry = 'Manufacturing';
  final List<String> _industryOptions = [
    'Manufacturing',
    'Automobile / Ancillary',
    'Mechanical',
    'Electronics',
    'Healthcare',
    'Construction',
    'Information Technology',
    'Retail & Logistics',
  ];

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _gstPanController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final data = await _apiService.getCompanyProfile();
    if (mounted) {
      _nameController.text = data['name'] ?? data['company_name'] ?? '';
      _websiteController.text = data['website'] ?? '';
      _emailController.text = data['email'] ?? '';
      _phoneController.text = data['phone_number'] ?? data['mobile'] ?? '';
      _locationController.text = data['location'] ?? '';
      _gstPanController.text = data['gst_pan'] ?? '';

      final ind = data['industry']?.toString() ?? '';
      if (ind.isNotEmpty && _industryOptions.contains(ind)) {
        _selectedIndustry = ind;
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final payload = {
      'company_name': _nameController.text.trim(),
      'name': _nameController.text.trim(),
      'website': _websiteController.text.trim(),
      'industry': _selectedIndustry,
      'email': _emailController.text.trim(),
      'phone_number': _phoneController.text.trim(),
      'location': _locationController.text.trim(),
      'gst_pan': _gstPanController.text.trim(),
    };

    final res = await _apiService.updateCompanyProfile(payload);
    if (mounted) {
      setState(() => _isSaving = false);
      if (res['status'] == true || res['success'] == true) {
        TopSnackBar.showSuccess(context, message: 'Company profile updated successfully!');
        Navigator.pop(context, true);
      } else {
        TopSnackBar.showError(context, message: res['message'] ?? 'Failed to update company profile');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Edit Company Profile',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: SizedBox(
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5C9A24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text(
                    'Save Company Details',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: const Color(0xFF5C9A24).withOpacity(0.12),
                            child: const Icon(Icons.business, size: 32, color: Color(0xFF5C9A24)),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Employer Information',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Keep your company information updated for candidates and institutes.',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Inputs Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'General Details',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: 'Company / Organization Name *',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter company name' : null,
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            value: _selectedIndustry,
                            decoration: InputDecoration(
                              labelText: 'Industry Sector',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                            items: _industryOptions
                                .map((ind) => DropdownMenuItem(value: ind, child: Text(ind)))
                                .toList(),
                            onChanged: (v) => setState(() => _selectedIndustry = v ?? _selectedIndustry),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _websiteController,
                            decoration: InputDecoration(
                              labelText: 'Official Website',
                              hintText: 'https://example.com',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: 'HR / Recruitment Email *',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter contact email' : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: 'Contact Phone Number',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _locationController,
                            decoration: InputDecoration(
                              labelText: 'Headquarters / City Location',
                              hintText: 'e.g. Pune, Maharashtra',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _gstPanController,
                            decoration: InputDecoration(
                              labelText: 'GSTIN / PAN Identification',
                              hintText: 'e.g. 27ABCDE1234F1Z5',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}

