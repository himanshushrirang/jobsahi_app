import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class CampusDriveDetailScreen extends StatefulWidget {
  final Map<String, dynamic> drive;

  const CampusDriveDetailScreen({super.key, required this.drive});

  static Future<void> open(BuildContext context, {required Map<String, dynamic> drive}) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => CampusDriveDetailScreen(drive: drive),
      ),
    );
  }

  @override
  State<CampusDriveDetailScreen> createState() => _CampusDriveDetailScreenState();
}

class _CampusDriveDetailScreenState extends State<CampusDriveDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final InstituteApiService _apiService = InstituteApiService();

  String get _requestId => (widget.drive['id'] ?? widget.drive['request_id'] ?? '').toString();

  List<CampusApplication> _applications = [];
  List<InstituteStudent> _allStudents = [];
  final Set<String> _selectedAppIds = {};
  final Set<String> _selectedStudentIdsForNomination = {};

  bool _isLoadingApplications = true;
  bool _isLoadingStudents = false;
  bool _isSubmitting = false;
  String _studentSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadApplications();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.index == 1 && _allStudents.isEmpty && !_isLoadingStudents) {
      _loadStudentsForNomination();
    }
  }

  Future<void> _loadApplications() async {
    setState(() => _isLoadingApplications = true);
    final apps = await _apiService.getDriveApplications(_requestId);
    if (mounted) {
      setState(() {
        _applications = apps;
        _isLoadingApplications = false;
        _selectedAppIds.clear();
      });
    }
  }

  Future<void> _loadStudentsForNomination() async {
    setState(() => _isLoadingStudents = true);
    final students = await _apiService.getStudents();
    if (mounted) {
      setState(() {
        _allStudents = students;
        _isLoadingStudents = false;
        _selectedStudentIdsForNomination.clear();
      });
    }
  }

  List<InstituteStudent> get _availableStudentsForNomination {
    final nominatedIds = _applications.map((a) => a.studentId).toSet();
    return _allStudents.where((s) {
      if (nominatedIds.contains(s.id)) return false;
      if (_studentSearchQuery.isEmpty) return true;
      final q = _studentSearchQuery.toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.email.toLowerCase().contains(q) ||
          s.rollNo.toLowerCase().contains(q) ||
          s.course.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _updateStatus(CampusApplication app, String newStatus) async {
    setState(() => _isSubmitting = true);
    final res = await _apiService.updateDriveApplicationStatus(
      _requestId,
      app.applicationId,
      newStatus,
    );
    if (mounted) {
      setState(() => _isSubmitting = false);
      if (res['status'] == true || res['success'] == true) {
        TopSnackBar.showSuccess(context, message: 'Status updated to $newStatus');
        _loadApplications();
      } else {
        TopSnackBar.showError(context, message: res['message'] ?? 'Failed to update status');
      }
    }
  }

  Future<void> _toggleSingleAttendance(CampusApplication app) async {
    setState(() => _isSubmitting = true);
    final targetState = !app.attended;
    final res = await _apiService.markAttendance(
      _requestId,
      [app.studentId],
      attended: targetState,
    );
    if (mounted) {
      setState(() => _isSubmitting = false);
      if (res['status'] == true || res['success'] == true) {
        TopSnackBar.showSuccess(
          context,
          message: targetState ? 'Marked Present' : 'Marked Absent',
        );
        _loadApplications();
      } else {
        TopSnackBar.showError(context, message: res['message'] ?? 'Failed to update attendance');
      }
    }
  }

  Future<void> _markBulkAttendance({required bool attended}) async {
    if (_selectedAppIds.isEmpty) {
      TopSnackBar.showError(context, message: 'Select at least one application');
      return;
    }

    final selectedStudentIds = _applications
        .where((a) => _selectedAppIds.contains(a.applicationId))
        .map((a) => a.studentId)
        .toList();

    setState(() => _isSubmitting = true);
    final res = await _apiService.markAttendance(
      _requestId,
      selectedStudentIds,
      attended: attended,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (res['status'] == true || res['success'] == true) {
        TopSnackBar.showSuccess(
          context,
          message: attended ? 'Marked selected as Present' : 'Marked selected as Absent',
        );
        _selectedAppIds.clear();
        _loadApplications();
      } else {
        TopSnackBar.showError(context, message: res['message'] ?? 'Failed to update attendance');
      }
    }
  }

  Future<void> _nominateSelected() async {
    if (_selectedStudentIdsForNomination.isEmpty) {
      TopSnackBar.showError(context, message: 'Please select at least one student');
      return;
    }

    setState(() => _isSubmitting = true);
    final res = await _apiService.nominate(
      _requestId,
      _selectedStudentIdsForNomination.toList(),
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (res['status'] == true || res['success'] == true) {
        TopSnackBar.showSuccess(context, message: 'Students nominated successfully!');
        _selectedStudentIdsForNomination.clear();
        await _loadApplications();
        _tabController.animateTo(0);
      } else {
        TopSnackBar.showError(context, message: res['message'] ?? 'Failed to nominate students');
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selected':
        return const Color(0xFF16A34A);
      case 'interviewed':
        return const Color(0xFF9333EA);
      case 'shortlisted':
        return const Color(0xFF2563EB);
      case 'rejected':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFD97706);
    }
  }

  Color _getStatusBg(String status) {
    switch (status.toLowerCase()) {
      case 'selected':
        return const Color(0xFFDCFCE7);
      case 'interviewed':
        return const Color(0xFFF3E8FF);
      case 'shortlisted':
        return const Color(0xFFEFF6FF);
      case 'rejected':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFFEF3C7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.drive['title'] ?? widget.drive['requirement'] ?? 'Campus Placement Drive';
    final company = widget.drive['company_name'] ?? widget.drive['organizer'] ?? 'Partner Employers';
    final date = widget.drive['preferred_date'] ?? widget.drive['start_date'] ?? 'Upcoming';
    final venue = widget.drive['venue'] ?? widget.drive['city'] ?? 'Campus Venue';
    final status = (widget.drive['status'] ?? widget.drive['drive_status'] ?? 'pending').toString();
    final isApproved = status.toLowerCase() == 'approved';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Campus Drive Details',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: () {
              _loadApplications();
              if (_tabController.index == 1) _loadStudentsForNomination();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title.toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusBg(status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _getStatusColor(status)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Organizer / Company: $company',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF5C9A24)),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(date.toString(), style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    const SizedBox(width: 14),
                    const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        venue.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!isApproved)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFFD97706), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This campus drive request is currently ${status.toUpperCase()}. Live applications and company interviews activate once approved by Admin.',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF92400E)),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF5C9A24),
              unselectedLabelColor: const Color(0xFF64748B),
              indicatorColor: const Color(0xFF5C9A24),
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: [
                Tab(text: 'Nominated (${_applications.length})'),
                const Tab(text: 'Nominate Students'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildApplicationsTab(),
                _buildNominateTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationsTab() {
    if (_isLoadingApplications) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)));
    }

    if (_applications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 54, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              'No students nominated yet',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Switch to "Nominate Students" tab to add students.',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (_selectedAppIds.isNotEmpty)
          Container(
            color: const Color(0xFFEAF8EE),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${_selectedAppIds.length} Selected',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _isSubmitting ? null : () => _markBulkAttendance(attended: true),
                  icon: const Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF16A34A)),
                  label: const Text('Present', style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                ),
                TextButton.icon(
                  onPressed: _isSubmitting ? null : () => _markBulkAttendance(attended: false),
                  icon: const Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFDC2626)),
                  label: const Text('Absent', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _applications.length,
            itemBuilder: (context, index) {
              final app = _applications[index];
              final isSelected = _selectedAppIds.contains(app.applicationId);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF5C9A24) : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: isSelected,
                          activeColor: const Color(0xFF5C9A24),
                          onChanged: (val) {
                            setState(() {
                              if (val == true) {
                                _selectedAppIds.add(app.applicationId);
                              } else {
                                _selectedAppIds.remove(app.applicationId);
                              }
                            });
                          },
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                              ),
                              if (app.email.isNotEmpty)
                                Text(app.email, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              if (app.phone.isNotEmpty)
                                Text(app.phone, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _getStatusBg(app.status),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                app.status.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _getStatusColor(app.status),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: _isSubmitting ? null : () => _toggleSingleAttendance(app),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: app.attended ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      app.attended ? Icons.check_circle : Icons.radio_button_unchecked,
                                      size: 12,
                                      color: app.attended ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      app.attended ? 'Present' : 'Absent',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: app.attended ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (app.preferences.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: app.preferences
                            .map((p) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Text(p, style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                                ))
                            .toList(),
                      ),
                    ],
                    if (app.canManage) ...[
                      const Divider(height: 16, color: Color(0xFFF1F5F9)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Text('Change Status: ', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          PopupMenuButton<String>(
                            tooltip: 'Update selection status',
                            onSelected: (val) => _updateStatus(app, val),
                            itemBuilder: (ctx) => const [
                              PopupMenuItem(value: 'pending', child: Text('Pending')),
                              PopupMenuItem(value: 'shortlisted', child: Text('Shortlisted')),
                              PopupMenuItem(value: 'interviewed', child: Text('Interview Done')),
                              PopupMenuItem(value: 'selected', child: Text('Selected')),
                              PopupMenuItem(value: 'rejected', child: Text('Rejected')),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Text('Update', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                                  Icon(Icons.arrow_drop_down, size: 16, color: Color(0xFF334155)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNominateTab() {
    if (_isLoadingStudents) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)));
    }

    final available = _availableStudentsForNomination;

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: TextField(
            onChanged: (val) => setState(() => _studentSearchQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'Search by student name, roll number, course...',
              prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF64748B)),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
        ),
        if (_selectedStudentIdsForNomination.isNotEmpty)
          Container(
            color: const Color(0xFFEAF8EE),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text(
                  '${_selectedStudentIdsForNomination.length} selected for nomination',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5C9A24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isSubmitting ? null : _nominateSelected,
                  child: _isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Nominate Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ),
        Expanded(
          child: available.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No additional students to nominate',
                        style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: available.length,
                  itemBuilder: (context, index) {
                    final student = available[index];
                    final isChecked = _selectedStudentIdsForNomination.contains(student.id);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isChecked ? const Color(0xFF5C9A24) : const Color(0xFFE2E8F0),
                          width: isChecked ? 1.5 : 1,
                        ),
                      ),
                      child: CheckboxListTile(
                        value: isChecked,
                        activeColor: const Color(0xFF5C9A24),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedStudentIdsForNomination.add(student.id);
                            } else {
                              _selectedStudentIdsForNomination.remove(student.id);
                            }
                          });
                        },
                        title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text(
                          [
                            if (student.rollNo.isNotEmpty) 'Roll: ${student.rollNo}',
                            if (student.course.isNotEmpty) student.course,
                            if (student.batch.isNotEmpty) student.batch,
                          ].join(' • '),
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
