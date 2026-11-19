import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/services/app_preferences.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../services/institute_api_service.dart';

class InstituteSettingsScreen extends StatefulWidget {
  const InstituteSettingsScreen({super.key});

  @override
  State<InstituteSettingsScreen> createState() => _InstituteSettingsScreenState();
}

class _InstituteSettingsScreenState extends State<InstituteSettingsScreen> {
  final InstituteApiService _apiService = InstituteApiService();

  Map<String, dynamic> _profile = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final prefs = AppPreferences.instance;
    await prefs.initialize();
    final name = await prefs.getUserName();
    final email = await prefs.getUserEmail();
    final phone = await prefs.getUserPhone();

    final profileData = await _apiService.getInstituteProfile();

    if (mounted) {
      setState(() {
        _profile = {
          'name': name ?? '',
          'email': email ?? '',
          'phone': phone ?? '',
          ...profileData,
        };
        _isLoading = false;
      });
    }
  }

  void _showEditProfileSheet() {
    final instituteNameCtrl = TextEditingController(text: (_profile['institute_name'] ?? _profile['name'] ?? '').toString());
    final userNameCtrl = TextEditingController(text: (_profile['user_name'] ?? _profile['name'] ?? '').toString());
    final emailCtrl = TextEditingController(text: (_profile['email'] ?? '').toString());
    final phoneCtrl = TextEditingController(text: (_profile['phone_number'] ?? _profile['phone'] ?? '').toString());
    final addressCtrl = TextEditingController(text: (_profile['address'] ?? '').toString());
    final websiteCtrl = TextEditingController(text: (_profile['website'] ?? '').toString());
    final contactPersonCtrl = TextEditingController(text: (_profile['contact_person'] ?? '').toString());
    final contactDesigCtrl = TextEditingController(text: (_profile['contact_designation'] ?? '').toString());
    final descCtrl = TextEditingController(text: (_profile['description'] ?? '').toString());
    final postalCodeCtrl = TextEditingController(text: (_profile['postal_code'] ?? '').toString());
    final accreditationCtrl = TextEditingController(text: (_profile['accreditation'] ?? '').toString());
    final establishedYearCtrl = TextEditingController(text: (_profile['established_year'] ?? '').toString());
    final regNoCtrl = TextEditingController(text: (_profile['registration_number'] ?? '').toString());

    String instituteType = (_profile['institute_type'] ?? 'College').toString();
    const instituteTypes = [
      'College',
      'University',
      'ITI',
      'Polytechnic',
      'Training Center',
      'Coaching Institute',
      'Skill Development Center',
    ];
    if (!instituteTypes.contains(instituteType)) {
      instituteType = 'College';
    }

    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Institute Profile',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildField(instituteNameCtrl, 'Institute Name *', 'e.g. National Institute of Tech'),
                const SizedBox(height: 12),
                _buildField(userNameCtrl, 'Institute Display / Short Name', 'e.g. NIT College'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildField(emailCtrl, 'Primary Email *', 'info@college.edu', keyboard: TextInputType.emailAddress)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(phoneCtrl, 'Mobile Number', '9876543210', keyboard: TextInputType.phone)),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: instituteType,
                  decoration: InputDecoration(
                    labelText: 'Institute Type',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  items: instituteTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (val) => setSheetState(() => instituteType = val ?? 'College'),
                ),
                const SizedBox(height: 12),
                _buildField(addressCtrl, 'Full Campus Address', 'Street, City, State', maxLines: 2),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildField(postalCodeCtrl, 'Pincode', '110001', keyboard: TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(establishedYearCtrl, 'Established Year', '2005', keyboard: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildField(websiteCtrl, 'Website URL', 'https://college.edu'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildField(regNoCtrl, 'Registration Number', 'REG-123456')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(accreditationCtrl, 'Accreditation', 'NAAC A+ / NBA')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildField(contactPersonCtrl, 'Primary Contact Person', 'Dr. Sharma')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(contactDesigCtrl, 'Designation', 'Director / Principal')),
                  ],
                ),
                const SizedBox(height: 12),
                _buildField(descCtrl, 'About Institute', 'Overview, achievements and placement highlights', maxLines: 3),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5C9A24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: isSaving
                        ? null
                        : () async {
                            final name = instituteNameCtrl.text.trim();
                            if (name.isEmpty) {
                              TopSnackBar.showError(context, message: 'Institute name is required');
                              return;
                            }
                            setSheetState(() => isSaving = true);
                            final payload = {
                              'institute_name': name,
                              'user_name': userNameCtrl.text.trim().isNotEmpty ? userNameCtrl.text.trim() : name,
                              'email': emailCtrl.text.trim(),
                              'phone_number': phoneCtrl.text.trim(),
                              'institute_type': instituteType,
                              'address': addressCtrl.text.trim(),
                              'postal_code': postalCodeCtrl.text.trim(),
                              'website': websiteCtrl.text.trim(),
                              'registration_number': regNoCtrl.text.trim(),
                              'accreditation': accreditationCtrl.text.trim(),
                              'contact_person': contactPersonCtrl.text.trim(),
                              'contact_designation': contactDesigCtrl.text.trim(),
                              'description': descCtrl.text.trim(),
                              'established_year': int.tryParse(establishedYearCtrl.text.trim()),
                            };
                            final res = await _apiService.updateInstituteProfileWithMessage(payload);
                            if (context.mounted) {
                              Navigator.pop(ctx);
                              if (res['status'] == true || res['success'] == true) {
                                TopSnackBar.showSuccess(context, message: 'Profile updated successfully');
                                _loadProfile();
                              } else {
                                TopSnackBar.showError(context, message: res['message'] ?? 'Failed to update profile');
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Save Profile Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showOfficerDetailsSheet() {
    final nameCtrl = TextEditingController(text: (_profile['contact_person'] ?? '').toString());
    final desigCtrl = TextEditingController(text: (_profile['contact_designation'] ?? 'Placement Officer / TPO').toString());
    final emailCtrl = TextEditingController(text: (_profile['email'] ?? '').toString());
    final phoneCtrl = TextEditingController(text: (_profile['phone_number'] ?? _profile['phone'] ?? '').toString());
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Placement Officer / TPO Contact',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildField(nameCtrl, 'Officer Name *', 'e.g. Prof. R. K. Sharma'),
              const SizedBox(height: 12),
              _buildField(desigCtrl, 'Designation', 'e.g. Head - Training & Placement'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildField(emailCtrl, 'Official Email *', 'tpo@college.edu', keyboard: TextInputType.emailAddress)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(phoneCtrl, 'Mobile Number', '9876543210', keyboard: TextInputType.phone)),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5C9A24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          setSheetState(() => isSaving = true);
                          final payload = {
                            'contact_person': nameCtrl.text.trim(),
                            'contact_designation': desigCtrl.text.trim(),
                            'email': emailCtrl.text.trim(),
                            'phone_number': phoneCtrl.text.trim(),
                          };
                          final res = await _apiService.updateInstituteProfileWithMessage(payload);
                          if (context.mounted) {
                            Navigator.pop(ctx);
                            if (res['status'] == true || res['success'] == true) {
                              TopSnackBar.showSuccess(context, message: 'Placement Officer details saved');
                              _loadProfile();
                            } else {
                              TopSnackBar.showError(context, message: res['message'] ?? 'Failed to update details');
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Officer Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDocumentsSheet() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24))),
    );
    final docs = await _apiService.getDocuments();
    if (mounted) Navigator.pop(context);
    if (!mounted) return;

    final docLabels = {
      'registration_certificate': 'Registration Certificate',
      'accreditation_certificate': 'Accreditation Document',
      'pancard': 'Institute PAN Card',
      'address_proof': 'Campus Address Proof',
      'institute_logo': 'Institute Logo',
    };

    String selectedDocType = 'registration_certificate';
    bool isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Institute Documents',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Upload New Document', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDocType,
                      decoration: InputDecoration(
                        labelText: 'Document Type',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                      items: docLabels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                      onChanged: (val) => setSheetState(() => selectedDocType = val ?? 'registration_certificate'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5C9A24),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: isUploading
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.upload_file, size: 18, color: Colors.white),
                        label: const Text('Choose File & Upload', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        onPressed: isUploading
                            ? null
                            : () async {
                                final result = await FilePicker.platform.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                                );
                                if (result != null && result.files.single.path != null) {
                                  setSheetState(() => isUploading = true);
                                  final path = result.files.single.path!;
                                  final name = result.files.single.name;
                                  final res = await _apiService.uploadDocument(
                                    docType: selectedDocType,
                                    filePath: path,
                                    fileName: name,
                                  );
                                  setSheetState(() => isUploading = false);
                                  if (context.mounted) {
                                    if (res['status'] == true || res['success'] == true) {
                                      TopSnackBar.showSuccess(context, message: 'Document uploaded successfully');
                                      Navigator.pop(ctx);
                                    } else {
                                      TopSnackBar.showError(context, message: res['message'] ?? 'Upload failed');
                                    }
                                  }
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Active Documents on File', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
              const SizedBox(height: 8),
              if (docs.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text('No documents uploaded yet', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)))),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.35),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final label = docLabels[doc.type] ?? doc.name;
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFEAF8EE),
                          child: Icon(Icons.description_outlined, color: Color(0xFF5C9A24), size: 18),
                        ),
                        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text(doc.name, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        trailing: const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 16),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out from your Institute account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final authBloc = BlocProvider.of<AuthBloc>(context);
              authBloc.add(LogoutEvent());
              if (context.mounted) {
                context.go(AppRoutes.loginOtpEmail);
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, String hint, {int maxLines = 1, TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final instituteName = (_profile['institute_name'] ?? _profile['name'] ?? 'Jobsahi Institute').toString();
    final userEmail = (_profile['email'] ?? '').toString();
    final officerName = (_profile['contact_person'] ?? '').toString();
    final address = (_profile['address'] ?? '').toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Institute Settings',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: const Color(0xFF5C9A24).withValues(alpha: 0.12),
                          child: const Icon(Icons.account_balance, size: 36, color: Color(0xFF5C9A24)),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          instituteName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        if (userEmail.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(userEmail, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        ],
                        if (officerName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text('TPO: $officerName', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF5C9A24))),
                        ],
                        if (address.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(address, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF5C9A24),
                            side: const BorderSide(color: Color(0xFF5C9A24)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Edit Institute Profile', style: TextStyle(fontWeight: FontWeight.bold)),
                          onPressed: _showEditProfileSheet,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionTitle('Institute Administration'),
                  _buildTile(Icons.badge_outlined, 'Placement Officer Details', _showOfficerDetailsSheet),
                  _buildTile(Icons.person_pin_outlined, 'Faculty Members', () => context.push(AppRoutes.instituteFaculty)),
                  _buildTile(Icons.notifications_active_outlined, 'Automated Drive Alerts', () => context.push(AppRoutes.instituteAlerts)),
                  _buildTile(Icons.folder_shared_outlined, 'Accreditation & Verification Documents', _showDocumentsSheet),
                  const SizedBox(height: 16),
                  _buildSectionTitle('Account & Security'),
                  _buildTile(Icons.lock_outline, 'Change Password', () => context.push(AppRoutes.changePassword)),
                  _buildTile(Icons.help_outline, 'Help & Support Desk', () => context.push(AppRoutes.contactUs)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: _handleLogout,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4, left: 4),
        child: Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
        ),
      ),
    );
  }

  Widget _buildTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, size: 20, color: const Color(0xFF475569)),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF94A3B8)),
      ),
    );
  }
}
