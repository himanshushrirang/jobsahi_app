import 'package:flutter/material.dart';
import '../services/recruiter_api_service.dart';

class RecruiterCandidatesScreen extends StatefulWidget {
  const RecruiterCandidatesScreen({super.key});

  @override
  State<RecruiterCandidatesScreen> createState() => _RecruiterCandidatesScreenState();
}

class _RecruiterCandidatesScreenState extends State<RecruiterCandidatesScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  List<Map<String, dynamic>> _applicants = [];
  bool _isLoading = true;
  String _selectedStage = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _stages = [
    'All',
    'Applied',
    'Shortlisted',
    'Interview',
    'Hired',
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
    final list = await _apiService.getApplicants();
    if (mounted) {
      setState(() {
        _applicants = list;
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredApplicants {
    return _applicants.where((applicant) {
      final name = (applicant['name'] ?? applicant['student_name'] ?? applicant['candidate_name'] ?? '').toString().toLowerCase();
      final job = (applicant['job_title'] ?? applicant['title'] ?? '').toString().toLowerCase();
      final status = (applicant['status'] ?? applicant['application_status'] ?? 'Applied').toString().toLowerCase();

      final matchesSearch = _searchQuery.isEmpty || name.contains(_searchQuery.toLowerCase()) || job.contains(_searchQuery.toLowerCase());
      final matchesStage = _selectedStage == 'All' || status == _selectedStage.toLowerCase();

      return matchesSearch && matchesStage;
    }).toList();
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
                    hintText: 'Search by candidate name or job...',
                    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                    prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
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
                              final item = list[index];
                              final name = item['name'] ?? item['student_name'] ?? item['candidate_name'] ?? 'Candidate';
                              final job = item['job_title'] ?? item['title'] ?? 'Position';
                              final status = item['status'] ?? item['application_status'] ?? 'Applied';
                              final email = item['email'] ?? '';
                              final phone = item['phone'] ?? item['mobile'] ?? '';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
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
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: const Color(0xFF5C9A24).withOpacity(0.12),
                                          child: Text(
                                            name.toString().isNotEmpty ? name.toString()[0].toUpperCase() : 'C',
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                name.toString(),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                                              ),
                                              Text(
                                                'Applied for: $job',
                                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDCFCE7),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            status.toString(),
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (email.isNotEmpty || phone.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          if (email.isNotEmpty) ...[
                                            const Icon(Icons.email_outlined, size: 14, color: Color(0xFF94A3B8)),
                                            const SizedBox(width: 4),
                                            Text(email.toString(), style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                            const SizedBox(width: 12),
                                          ],
                                          if (phone.isNotEmpty) ...[
                                            const Icon(Icons.phone_outlined, size: 14, color: Color(0xFF94A3B8)),
                                            const SizedBox(width: 4),
                                            Text(phone.toString(), style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ],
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

