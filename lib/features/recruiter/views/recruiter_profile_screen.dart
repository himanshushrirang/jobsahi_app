import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/services/app_preferences.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../services/recruiter_api_service.dart';

class RecruiterProfileScreen extends StatefulWidget {
  const RecruiterProfileScreen({super.key});

  @override
  State<RecruiterProfileScreen> createState() => _RecruiterProfileScreenState();
}

class _RecruiterProfileScreenState extends State<RecruiterProfileScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  String _companyName = 'Company / Recruiter';
  String _userEmail = '';
  String _userPhone = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = AppPreferences.instance;
    await prefs.initialize();
    final name = await prefs.getUserName();
    final email = await prefs.getUserEmail();
    final phone = await prefs.getUserPhone();

    final profile = await _apiService.getCompanyProfile();

    if (mounted) {
      setState(() {
        final company = profile['company_name']?.toString().trim() ?? '';
        _companyName = company.isNotEmpty ? company : ((name != null && name.trim().isNotEmpty) ? name : 'Jobsahi Recruiter');
        _userEmail = profile['email']?.toString() ?? email ?? '';
        _userPhone = profile['phone_number']?.toString() ?? phone ?? '';
        _isLoading = false;
      });
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out from your Recruiter account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Company & Settings',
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
                  // Profile card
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
                          backgroundColor: const Color(0xFF5C9A24).withOpacity(0.12),
                          child: const Icon(Icons.business, size: 36, color: Color(0xFF5C9A24)),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _companyName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        if (_userEmail.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            _userEmail,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                        if (_userPhone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            _userPhone,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Settings items
                  _buildSectionTitle('Recruiter Workspace'),
                  _buildTile(Icons.info_outline, 'Company Details & Branding', () => context.push(AppRoutes.recruiterEditCompany).then((_) => _loadProfile())),
                  _buildTile(Icons.school_outlined, 'Campus Drive Mappings', () => context.push(AppRoutes.recruiterCampusDrives)),
                  _buildTile(Icons.bar_chart, 'Analytics & Hiring Reports', () => context.push(AppRoutes.recruiterAnalytics)),
                  _buildTile(Icons.quiz_outlined, 'Skill Tests', () => context.push(AppRoutes.recruiterSkillTests)),

                  const SizedBox(height: 16),
                  _buildSectionTitle('Account & Security'),
                  _buildTile(Icons.lock_outline, 'Change Password', () => context.push(AppRoutes.changePassword)),
                  _buildTile(Icons.headset_mic_outlined, 'Help & Support', () => context.push(AppRoutes.contactUs)),

                  const SizedBox(height: 20),
                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEF4444),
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

