import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class RecruiterJobsScreen extends StatefulWidget {
  const RecruiterJobsScreen({super.key});

  @override
  State<RecruiterJobsScreen> createState() => _RecruiterJobsScreenState();
}

class _RecruiterJobsScreenState extends State<RecruiterJobsScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  List<RecruiterJob> _allJobs = [];
  bool _isLoading = true;
  String _selectedStatus = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchJobs() async {
    setState(() => _isLoading = true);
    final jobs = await _apiService.getRecruiterJobs();
    if (mounted) {
      setState(() {
        _allJobs = jobs;
        _isLoading = false;
      });
    }
  }

  List<RecruiterJob> get _filteredJobs {
    return _allJobs.where((job) {
      final matchesSearch = _searchQuery.isEmpty ||
          job.jobTitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          job.location.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          job.jobSector.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = switch (_selectedStatus) {
        'All' => true,
        'Pending approval' => job.adminAction == 'pending',
        'Rejected' => job.adminAction == 'rejected',
        _ => job.status == _selectedStatus.toLowerCase(),
      };

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _handleDeleteJob(RecruiterJob job) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Job'),
        content: Text('Are you sure you want to delete "${job.jobTitle}"? This action cannot be undone.'),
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
              final success = await _apiService.deleteJob(job.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Job deleted successfully' : 'Failed to delete job'),
                    backgroundColor: success ? const Color(0xFF5C9A24) : const Color(0xFFEF4444),
                  ),
                );
                if (success) _fetchJobs();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _filteredJobs;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Manage Jobs',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _fetchJobs,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF5C9A24),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Post Job', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () async {
          final res = await context.push(AppRoutes.recruiterPostJob);
          if (res == true) _fetchJobs();
        },
      ),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                // Search Input
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search by title, location or skill...',
                    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                    prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Status Tabs Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Open', 'Paused', 'Closed', 'Pending approval', 'Rejected'].map((status) {
                      final isSelected = _selectedStatus == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(status),
                          selected: isSelected,
                          selectedColor: const Color(0xFF5C9A24),
                          backgroundColor: const Color(0xFFF1F5F9),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF475569),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 12,
                          ),
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedStatus = status);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Jobs List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
                : RefreshIndicator(
                    onRefresh: _fetchJobs,
                    color: const Color(0xFF5C9A24),
                    child: jobs.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                              Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.work_off_outlined, size: 56, color: Colors.grey.shade400),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No jobs found',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Tap "+ Post Job" to publish a new job opening.',
                                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: jobs.length,
                            itemBuilder: (context, index) {
                              final job = jobs[index];
                              return _buildJobCard(job);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _editJob(RecruiterJob job) async {
    final res = await context.push(AppRoutes.recruiterPostJob, extra: job);
    if (res == true) _fetchJobs();
  }

  Widget _pill(String text, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg)),
    );
  }

  void _showJobDetail(RecruiterJob job) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _JobDetailSheet(
        job: job,
        apiService: _apiService,
        onEdit: () {
          Navigator.of(ctx).pop();
          _editJob(job);
        },
      ),
    );
  }

  Widget _buildJobCard(RecruiterJob job) {
    return GestureDetector(
      onTap: () => _showJobDetail(job),
      child: Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Title and Status pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.jobTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      if (job.jobSector.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          job.jobSector,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5C9A24),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _pill(job.statusLabel, job.status == 'open' ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                        job.status == 'open' ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9)),
                    if (job.approvalLabel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      _pill(
                        job.approvalLabel,
                        job.adminAction == 'approved'
                            ? const Color(0xFF2563EB)
                            : job.adminAction == 'rejected'
                                ? const Color(0xFFDC2626)
                                : const Color(0xFFB45309),
                        job.adminAction == 'approved'
                            ? const Color(0xFFDBEAFE)
                            : job.adminAction == 'rejected'
                                ? const Color(0xFFFEE2E2)
                                : const Color(0xFFFEF3C7),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Metadata row: Location, Type, Experience
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                if (job.location.isNotEmpty)
                  _buildIconTag(Icons.location_on_outlined, job.location),
                _buildIconTag(Icons.work_outline, job.jobTypeLabel),
                if (job.experience.isNotEmpty)
                  _buildIconTag(Icons.history, job.experience),
                if (job.minSalary.isNotEmpty || job.maxSalary.isNotEmpty)
                  _buildIconTag(Icons.currency_rupee, '₹${job.minSalary} - ₹${job.maxSalary}'),
              ],
            ),
            const SizedBox(height: 12),

            // Skills chips
            if (job.skills.isNotEmpty) ...[
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: job.skills.take(4).map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(fontSize: 10, color: Color(0xFF475569)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],

            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 10),

            // Bottom actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.people_outline, size: 16, color: Color(0xFF2563EB)),
                    const SizedBox(width: 4),
                    Text(
                      '${job.applicantsCount} Applicants',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility_outlined, size: 18, color: Color(0xFF475569)),
                      tooltip: 'View',
                      onPressed: () => _showJobDetail(job),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF5C9A24)),
                      tooltip: 'Edit',
                      onPressed: () => _editJob(job),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
                      tooltip: 'Delete',
                      onPressed: () => _handleDeleteJob(job),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildIconTag(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
      ],
    );
  }
}


class _JobDetailSheet extends StatefulWidget {
  final RecruiterJob job;
  final RecruiterApiService apiService;
  final VoidCallback onEdit;

  const _JobDetailSheet({required this.job, required this.apiService, required this.onEdit});

  @override
  State<_JobDetailSheet> createState() => _JobDetailSheetState();
}

class _JobDetailSheetState extends State<_JobDetailSheet> {
  RecruiterJobDetail? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    widget.apiService.getJobDetail(widget.job.id).then((d) {
      if (mounted) {
        setState(() {
          _detail = d;
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final job = _detail?.job ?? widget.job;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Text(job.jobTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          if (job.jobSector.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(job.jobSector, style: const TextStyle(fontSize: 13, color: Color(0xFF5C9A24), fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 16),
          if (_loading)
            const LinearProgressIndicator(color: Color(0xFF5C9A24))
          else if (_detail != null)
            Row(
              children: [
                _stat('Views', _detail!.totalViews),
                _stat('Applied', _detail!.totalApplications),
                _stat('Shortlisted', _detail!.shortlistedApplications),
                _stat('Selected', _detail!.selectedApplications),
              ],
            ),
          const SizedBox(height: 16),
          _row('Status', '${job.statusLabel}${job.approvalLabel.isNotEmpty ? ' · ${job.approvalLabel}' : ''}'),
          _row('Employment type', job.jobTypeLabel),
          _row('Location', job.location),
          _row('Salary', (job.minSalary.isEmpty && job.maxSalary.isEmpty) ? '' : '₹${job.minSalary} - ₹${job.maxSalary} / month'),
          _row('Experience', job.experience),
          _row('Openings', job.vacancies),
          _row('Apply by', job.closingDateOnly),
          _row('Contact', [job.contactPerson, job.contactPhone].where((e) => e.isNotEmpty).join(' · ')),
          _row('Additional contact', job.additionalContact),
          if (job.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Skills', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: job.skills
                  .map((s) => Chip(
                        label: Text(s, style: const TextStyle(fontSize: 11)),
                        backgroundColor: const Color(0xFFF1F5F9),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
          ],
          if (job.jobDescription.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Description', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
            const SizedBox(height: 6),
            Text(job.jobDescription, style: const TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFF334155))),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: widget.onEdit,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit Job', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5C9A24),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, int value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Text('$value', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
          ),
        ],
      ),
    );
  }
}
