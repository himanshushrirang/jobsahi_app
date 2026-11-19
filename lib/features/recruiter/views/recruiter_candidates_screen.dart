import 'package:flutter/material.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';
import 'candidate_detail_sheet.dart';
import 'schedule_interview_screen.dart';

class RecruiterCandidatesScreen extends StatefulWidget {
  const RecruiterCandidatesScreen({super.key});

  @override
  State<RecruiterCandidatesScreen> createState() => _RecruiterCandidatesScreenState();
}

class _RecruiterCandidatesScreenState extends State<RecruiterCandidatesScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  List<RecruiterApplicant> _applicants = [];
  bool _isLoading = true;
  String _selectedStage = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _stages = [
    'All',
    'Applied',
    'Shortlisted',
    'Selected',
    'Rejected',
  ];

  @override
  void initState() {
    super.initState();
    _fetchApplicants();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchApplicants() async {
    setState(() => _isLoading = true);
    final list = await _apiService.getApplicantsTyped();
    if (mounted) {
      setState(() {
        _applicants = list;
        _isLoading = false;
      });
    }
  }

  List<RecruiterApplicant> get _filteredApplicants {
    return _applicants.where((applicant) {
      final name = applicant.name.toLowerCase();
      final job = applicant.jobTitle.toLowerCase();
      final status = applicant.status.toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          name.contains(_searchQuery.toLowerCase()) ||
          job.contains(_searchQuery.toLowerCase()) ||
          applicant.skills.any((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesStage = _selectedStage == 'All' ||
          status.contains(_selectedStage.toLowerCase());

      return matchesSearch && matchesStage;
    }).toList();
  }

  void _openCandidateDetail(RecruiterApplicant candidate) {
    CandidateDetailSheet.show(
      context,
      candidate: candidate,
      onStatusUpdated: (updated) {
        setState(() {
          final idx = _applicants.indexWhere((a) => a.applicationId == updated.applicationId);
          if (idx != -1) {
            _applicants[idx] = updated;
          }
        });
      },
    );
  }

  Future<void> _quickUpdateStatus(RecruiterApplicant applicant, String newStatus) async {
    final success = await _apiService.updateApplicationStatus(
      applicationId: applicant.applicationId,
      status: newStatus,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${applicant.name} moved to $newStatus'),
            backgroundColor: const Color(0xFF5C9A24),
          ),
        );
        setState(() {
          final idx = _applicants.indexWhere((a) => a.applicationId == applicant.applicationId);
          if (idx != -1) {
            _applicants[idx] = applicant.copyWith(status: newStatus);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredApplicants;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Candidate Pipeline',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _fetchApplicants,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search by candidate name, job, or skill...',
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _stages.map((stage) {
                      final isSelected = _selectedStage == stage;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(stage),
                          selected: isSelected,
                          selectedColor: const Color(0xFF5C9A24),
                          backgroundColor: const Color(0xFFF1F5F9),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF475569),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 12,
                          ),
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedStage = stage);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Candidate list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
                : RefreshIndicator(
                    onRefresh: _fetchApplicants,
                    color: const Color(0xFF5C9A24),
                    child: list.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                              Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.people_outline, size: 56, color: Colors.grey.shade400),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No applicants in this stage',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Candidates applying to your jobs will appear here.',
                                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: list.length,
                            itemBuilder: (context, index) {
                              final applicant = list[index];
                              return _buildApplicantCard(applicant);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicantCard(RecruiterApplicant applicant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openCandidateDetail(applicant),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFF5C9A24).withValues(alpha: 0.12),
                    child: Text(
                      applicant.name.isNotEmpty ? applicant.name[0].toUpperCase() : 'C',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF5C9A24)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          applicant.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Applied for: ${applicant.jobTitle}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusPill(applicant.status),
                ],
              ),
              const SizedBox(height: 12),

              // Metadata Tags (Experience, Location, Education)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (applicant.experience.isNotEmpty)
                    _buildMetaTag(context, Icons.history, applicant.experience),
                  if (applicant.location.isNotEmpty)
                    _buildMetaTag(context, Icons.location_on_outlined, applicant.location),
                  if (applicant.education.isNotEmpty)
                    _buildMetaTag(context, Icons.school_outlined, applicant.education),
                ],
              ),

              // Skills Chips
              if (applicant.skills.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: applicant.skills.take(3).map((skill) {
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
              ],

              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 10),

              // Bottom Actions Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Fast Stage Progression Buttons
                  Row(
                    children: [
                      if (applicant.status.toLowerCase() != 'shortlisted')
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            onTap: () => _quickUpdateStatus(applicant, 'Shortlisted'),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Shortlist',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                              ),
                            ),
                          ),
                        ),
                      InkWell(
                        onTap: () async {
                          final res = await ScheduleInterviewScreen.open(
                            context,
                            candidate: applicant,
                          );
                          if (res == true) _fetchApplicants();
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F3FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.calendar_month, size: 12, color: Color(0xFF7C3AED)),
                              SizedBox(width: 4),
                              Text(
                                'Interview',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // View Profile link
                  const Row(
                    children: [
                      Text(
                        'View Profile',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                      ),
                      SizedBox(width: 2),
                      Icon(Icons.chevron_right, size: 16, color: Color(0xFF5C9A24)),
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

  Widget _buildStatusPill(String status) {
    Color bg = const Color(0xFFF1F5F9);
    Color text = const Color(0xFF475569);

    final s = status.toLowerCase();
    if (s.contains('shortlist')) {
      bg = const Color(0xFFEFF6FF);
      text = const Color(0xFF2563EB);
    } else if (s.contains('interview')) {
      bg = const Color(0xFFF5F3FF);
      text = const Color(0xFF7C3AED);
    } else if (s.contains('select') || s.contains('hired')) {
      bg = const Color(0xFFDCFCE7);
      text = const Color(0xFF16A34A);
    } else if (s.contains('reject')) {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFDC2626);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: text),
      ),
    );
  }

  Widget _buildMetaTag(BuildContext context, IconData icon, String text) {
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - 64),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF64748B)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ),
        ],
      ),
    );
  }
}
