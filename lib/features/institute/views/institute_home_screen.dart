import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/services/app_preferences.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class InstituteHomeScreen extends StatefulWidget {
  const InstituteHomeScreen({super.key});

  @override
  State<InstituteHomeScreen> createState() => _InstituteHomeScreenState();
}

class _InstituteHomeScreenState extends State<InstituteHomeScreen> {
  final InstituteApiService _apiService = InstituteApiService();
  String _instituteName = 'Institute / College';
  String _userEmail = '';
  bool _isLoading = true;
  InstituteDashboardStats _stats = const InstituteDashboardStats();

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

    final stats = await _apiService.getDashboardStats();

    if (mounted) {
      setState(() {
        _instituteName = (name != null && name.trim().isNotEmpty) ? name : 'Institute Partner';
        _userEmail = email ?? '';
        _stats = stats;
        _isLoading = false;
      });
    }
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
                  color: const Color(0xFF5C9A24).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance,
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
                      _instituteName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      _userEmail.isNotEmpty ? _userEmail : 'Institute Portal',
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
              icon: const Icon(Icons.notifications_outlined, color: Color(0xFF5C9A24)),
              tooltip: 'Alerts',
              onPressed: () => context.push(AppRoutes.instituteAlerts),
            ),
            IconButton(
              icon: const Icon(Icons.person_add_alt_1, color: Color(0xFF5C9A24)),
              tooltip: 'Add Student',
              onPressed: () => context.push(AppRoutes.instituteAddStudent),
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
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5C9A24), Color(0xFF457519)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF5C9A24).withValues(alpha: 0.28),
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
                                    'Placement & Drive Hub 🎓',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Coordinate campus drives, manage student batches, and track placements seamlessly.',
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
                                      foregroundColor: const Color(0xFF457519),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Add Student', style: TextStyle(fontWeight: FontWeight.bold)),
                                    onPressed: () => context.push(AppRoutes.instituteAddStudent),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.school,
                              size: 64,
                              color: Colors.white24,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Institute Performance',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Placed Students',
                              value: '${_stats.placedStudents}',
                              icon: Icons.check_circle_outline,
                              color: const Color(0xFF16A34A),
                              onTap: () => context.push(AppRoutes.institutePlacements),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Total Courses',
                              value: '${_stats.totalCourses}',
                              icon: Icons.menu_book,
                              color: const Color(0xFF2563EB),
                              onTap: () => context.go(AppRoutes.instituteAcademics),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Offers Received',
                              value: '${_stats.offersReceived}',
                              icon: Icons.badge_outlined,
                              color: const Color(0xFF9333EA),
                              onTap: () => context.push(AppRoutes.institutePlacements),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Ongoing Drives',
                              value: '${_stats.ongoingDrives}',
                              icon: Icons.campaign_outlined,
                              color: const Color(0xFFD97706),
                              onTap: () => context.go(AppRoutes.instituteDrives),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Total Students',
                              value: '${_stats.totalStudents}',
                              icon: Icons.groups,
                              color: const Color(0xFF0284C7),
                              onTap: () => context.go(AppRoutes.instituteStudents),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Partner Companies',
                              value: '${_stats.partnerCompanies}',
                              icon: Icons.business,
                              color: const Color(0xFF059669),
                              onTap: () => context.go(AppRoutes.instituteDrives),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Institute Modules & Quick Links',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildQuickActionTile(
                        icon: Icons.school,
                        iconColor: const Color(0xFF5C9A24),
                        title: 'Student Directory',
                        subtitle: 'Search students by roll number, batch, course, or placement status',
                        onTap: () => context.go(AppRoutes.instituteStudents),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.campaign,
                        iconColor: const Color(0xFF059669),
                        title: 'Campus Drives',
                        subtitle: 'Request drives, nominate eligible students, and track results',
                        onTap: () => context.go(AppRoutes.instituteDrives),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.account_tree,
                        iconColor: const Color(0xFF2563EB),
                        title: 'Academics Structure',
                        subtitle: 'Manage departments, courses, and student batches',
                        onTap: () => context.go(AppRoutes.instituteAcademics),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.badge_outlined,
                        iconColor: const Color(0xFF9333EA),
                        title: 'Placement Records',
                        subtitle: 'Manage student placement offers, packages (LPA), and joining status',
                        onTap: () => context.push(AppRoutes.institutePlacements),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.person_pin_outlined,
                        iconColor: const Color(0xFF0284C7),
                        title: 'Faculty Members',
                        subtitle: 'Manage professors, lecturers, and academic instructors',
                        onTap: () => context.push(AppRoutes.instituteFaculty),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.notifications_active_outlined,
                        iconColor: const Color(0xFFD97706),
                        title: 'Drive Alerts',
                        subtitle: 'Real-time notifications and automated campus drive updates',
                        onTap: () => context.push(AppRoutes.instituteAlerts),
                      ),
                      _buildQuickActionTile(
                        icon: Icons.tune,
                        iconColor: const Color(0xFF475569),
                        title: 'Institute Settings & Docs',
                        subtitle: 'Placement officer contacts, verification documents, and profile details',
                        onTap: () => context.go(AppRoutes.instituteSettings),
                      ),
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
                    color: color.withValues(alpha: 0.12),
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
            color: iconColor.withValues(alpha: 0.12),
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
