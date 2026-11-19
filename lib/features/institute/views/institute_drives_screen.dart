import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../services/institute_api_service.dart';
import 'campus_drive_detail_screen.dart';
import 'request_campus_drive_screen.dart';

class InstituteDrivesScreen extends StatefulWidget {
  const InstituteDrivesScreen({super.key});

  @override
  State<InstituteDrivesScreen> createState() => _InstituteDrivesScreenState();
}

class _InstituteDrivesScreenState extends State<InstituteDrivesScreen> {
  final InstituteApiService _apiService = InstituteApiService();
  List<Map<String, dynamic>> _drives = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Live', 'Approved', 'Pending', 'Rejected'];

  @override
  void initState() {
    super.initState();
    _fetchDrives();
  }

  Future<void> _fetchDrives() async {
    setState(() => _isLoading = true);
    final list = await _apiService.getCampusDrives();
    if (mounted) {
      setState(() {
        _drives = list;
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredDrives {
    return _drives.where((drive) {
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Live') {
        return drive['is_live'] == true ||
            (drive['drive_status'] ?? '').toString().toLowerCase() == 'live';
      }
      final status = (drive['status'] ?? '').toString().toLowerCase();
      return status == _selectedFilter.toLowerCase();
    }).toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return const Color(0xFF16A34A);
      case 'rejected':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFD97706);
    }
  }

  Color _getStatusBg(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return const Color(0xFFDCFCE7);
      case 'rejected':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFFEF3C7);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredDrives;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Campus Drives',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _fetchDrives,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF5C9A24),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Request Drive', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () async {
          final res = await context.push(AppRoutes.instituteRequestDrive);
          if (res == true) _fetchDrives();
        },
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor: const Color(0xFF5C9A24),
                      backgroundColor: const Color(0xFFF1F5F9),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF475569),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedFilter = filter);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
                : RefreshIndicator(
                    onRefresh: _fetchDrives,
                    color: const Color(0xFF5C9A24),
                    child: filtered.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                              Center(
                                child: Column(
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF5C9A24).withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.campaign_outlined, size: 36, color: Color(0xFF5C9A24)),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'No Campus Drives Found',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                                    ),
                                    const SizedBox(height: 6),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 32),
                                      child: Text(
                                        'Tap "+ Request Drive" to coordinate a new campus drive with partner companies.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final drive = filtered[index];
                              final title = drive['title'] ?? drive['requirement'] ?? 'Campus Placement Drive';
                              final company = drive['company_name'] ?? drive['organizer'] ?? 'Partner Employers';
                              final date = drive['preferred_date'] ?? drive['start_date'] ?? 'Upcoming';
                              final status = (drive['status'] ?? drive['drive_status'] ?? 'pending').toString();
                              final isLive = drive['is_live'] == true ||
                                  (drive['drive_status'] ?? '').toString().toLowerCase() == 'live';
                              final adminRemarks = (drive['admin_remarks'] ?? '').toString().trim();
                              final venue = [
                                drive['venue'],
                                drive['city']
                              ].where((e) => e != null && e.toString().trim().isNotEmpty).join(', ');

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: InkWell(
                                  onTap: () => CampusDriveDetailScreen.open(context, drive: drive),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                title.toString(),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                                              ),
                                            ),
                                            if (isLive) ...[
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                margin: const EdgeInsets.only(right: 6),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFDCFCE7),
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: const Text(
                                                  'LIVE',
                                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                                                ),
                                              ),
                                            ],
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: _getStatusBg(status),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                status.toUpperCase(),
                                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _getStatusColor(status)),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Company / Organizer: $company',
                                          style: const TextStyle(fontSize: 13, color: Color(0xFF5C9A24), fontWeight: FontWeight.w600),
                                        ),
                                        if (venue.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF94A3B8)),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  venue,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        if (adminRemarks.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF8FAFC),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: const Color(0xFFE2E8F0)),
                                            ),
                                            child: Text(
                                              'Admin Remarks: $adminRemarks',
                                              style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today, size: 14, color: Color(0xFF94A3B8)),
                                            const SizedBox(width: 4),
                                            Text(date.toString(), style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                            const Spacer(),
                                            if (status.toLowerCase() == 'pending') ...[
                                              IconButton(
                                                icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF5C9A24)),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                tooltip: 'Edit Request',
                                                onPressed: () async {
                                                  final res = await Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) => RequestCampusDriveScreen(initialDrive: drive),
                                                    ),
                                                  );
                                                  if (res == true) _fetchDrives();
                                                },
                                              ),
                                              const SizedBox(width: 12),
                                            ],
                                            const Text(
                                              'Manage Drive',
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                                            ),
                                            const Icon(Icons.chevron_right, size: 14, color: Color(0xFF5C9A24)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
