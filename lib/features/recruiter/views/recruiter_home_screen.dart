import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/services/app_preferences.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class RecruiterHomeScreen extends StatefulWidget {
  const RecruiterHomeScreen({super.key});

  @override
  State<RecruiterHomeScreen> createState() => _RecruiterHomeScreenState();
}

class _RecruiterHomeScreenState extends State<RecruiterHomeScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  String _userName = 'Recruiter';
  String _userEmail = '';
  bool _isLoading = true;
  RecruiterDashboardData _dashboardData = const RecruiterDashboardData();

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    final prefs = AppPreferences.instance;
    await prefs.initialize();
    final name = await prefs.getUserName();
    final email = await prefs.getUserEmail();

    final dashboard = await _apiService.getDashboardData();

    if (mounted) {
      setState(() {
        _userName = (name != null && name.trim().isNotEmpty) ? name : 'Recruiter';
        _userEmail = email ?? '';
        _dashboardData = dashboard;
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
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is LogoutSuccess) {
          context.go(AppRoutes.loginOtpEmail);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF5C9A24).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.business,
                  color: Color(0xFF5C9A24),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      _userEmail.isNotEmpty ? _userEmail : 'Recruiter Portal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.post_add, color: Color(0xFF5C9A24)),
              tooltip: 'Post a Job',
              onPressed: () => context.push(AppRoutes.recruiterPostJob),
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Color(0xFF64748B)),
              tooltip: 'Sign Out',
              onPressed: _handleLogout,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
            : RefreshIndicator(
                onRefresh: _loadAllData,
                color: const Color(0xFF5C9A24),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5C9A24), Color(0xFF3F6D15)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF5C9A24).withOpacity(0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Hire Top Talent Fast 🚀',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Post jobs, track candidates, and schedule interviews in one unified workspace.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: const Color(0xFF3F6D15),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      shape: RoundedRectangleSilently(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Post Job Now', style: TextStyle(fontWeight: FontWeight.bold)),
                                    onPressed: () => context.push(AppRoutes.recruiterPostJob),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.work_history,
                              size: 64,
                              color: Colors.white24,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Metrics header
                      const Text(
                        'Hiring Pipeline Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Metric Cards Grid
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Jobs Posted',
                              value: '${_dashboardData.jobsPosted}',
                              icon: Icons.work,
                              color: const Color(0xFF2563EB),
                              onTap: () => context.go(AppRoutes.recruiterJobs),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Total Applicants',
                              value: '${_dashboardData.totalApplicants}',
                              icon: Icons.people,
                              color: const Color(0xFF059669),
                              onTap: () => context.go(AppRoutes.recruiterCandidates),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Shortlisted',
                              value: '${_dashboardData.shortlistedCount}',
                              icon: Icons.check_circle_outline,
                              color: const Color(0xFFD97706),
                              onTap: () => context.go(AppRoutes.recruiterCandidates),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Interviews',
                              value: '${_dashboardData.interviewsCount}',
                              icon: Icons.calendar_month,
                              color: const Color(0xFF7C3AED),
                              onTap: () => context.go(AppRoutes.recruiterInterviews),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Quick actions
                      const Text(
                        'Quick Management',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildQuickActionTile(
                        icon: Icons.playlist_add_check,
                        iconColor: const Color(0xFF2563EB),
                        title: 'Manage Posted Jobs',
                        subtitle: 'Review active openings, edit descriptions, or close positions',
                        onTap: () => context.go(AppRoutes.recruiterJobs),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.person_search,
                        iconColor: const Color(0xFF059669),
                        title: 'Candidate Pipeline',
                        subtitle: 'Evaluate applicant profiles, resumes, and change stages',
                        onTap: () => context.go(AppRoutes.recruiterCandidates),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.schedule,
                        iconColor: const Color(0xFF7C3AED),
                        title: 'Interview Scheduler',
                        subtitle: 'Schedule rounds, manage interview panels and meet links',
                        onTap: () => context.go(AppRoutes.recruiterInterviews),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.quiz_outlined,
                        iconColor: const Color(0xFFDB2777),
                        title: 'Skill Tests',
                        subtitle: 'Create and edit multiple-choice tests for each job',
                        onTap: () => context.push(AppRoutes.recruiterSkillTests),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.school_outlined,
                        iconColor: const Color(0xFF0284C7),
                        title: 'Campus Drive Mappings',
                        subtitle: 'Review assigned college drives, nominated candidates, and selections',
                        onTap: () => context.push(AppRoutes.recruiterCampusDrives),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.analytics_outlined,
                        iconColor: const Color(0xFF16A34A),
                        title: 'Hiring Analytics & Funnel',
                        subtitle: 'Analyze conversion rates, time-to-hire, and applicant dropoffs',
                        onTap: () => context.push(AppRoutes.recruiterAnalytics),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.apartment,
                        iconColor: const Color(0xFFEA580C),
                        title: 'Company Profile & Settings',
                        subtitle: 'Update company logo, branding and company details',
                        onTap: () => context.go(AppRoutes.recruiterProfile),
                      ),
                      const SizedBox(height: 20),

                      // Recent Activities
                      if (_dashboardData.recentActivities.isNotEmpty) ...[
                        const Text(
                          'Recent Activities',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._dashboardData.recentActivities.map((act) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: const Color(0xFF5C9A24).withOpacity(0.12),
                                    child: const Icon(Icons.notifications_outlined, size: 18, color: Color(0xFF5C9A24)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          act.title,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                        if (act.description.isNotEmpty)
                                          Text(
                                            act.description,
                                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    act.time,
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF94A3B8)),
      ),
    );
  }
}

// Helper for button shape
class RoundedRectangleSilently extends RoundedRectangleBorder {
  const RoundedRectangleSilently({super.borderRadius});
}
