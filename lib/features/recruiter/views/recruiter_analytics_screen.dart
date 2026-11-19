import 'package:flutter/material.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class RecruiterAnalyticsScreen extends StatefulWidget {
  const RecruiterAnalyticsScreen({super.key});

  @override
  State<RecruiterAnalyticsScreen> createState() => _RecruiterAnalyticsScreenState();
}

class _RecruiterAnalyticsScreenState extends State<RecruiterAnalyticsScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  RecruiterAnalyticsData _data = const RecruiterAnalyticsData();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    final data = await _apiService.getRecruiterAnalytics();
    if (mounted) {
      setState(() {
        _data = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Hiring Analytics & Reports',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _loadAnalytics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : RefreshIndicator(
              onRefresh: _loadAnalytics,
              color: const Color(0xFF5C9A24),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overview header banner
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2A590A), Color(0xFF5C9A24)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Recruitment Funnel',
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Interviews: ${_data.totalInterviews} • Rejected: ${_data.dropoffRate}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.insights, size: 48, color: Colors.white24),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Metrics Grid
                    const Text(
                      'Key Recruitment Metrics',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            title: 'Total Jobs',
                            value: '${_data.totalJobs}',
                            icon: Icons.work_outline,
                            color: const Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            title: 'Active Openings',
                            value: '${_data.activeJobs}',
                            icon: Icons.check_circle_outline,
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            title: 'Total Applicants',
                            value: '${_data.totalApplicants}',
                            icon: Icons.people_outline,
                            color: const Color(0xFF7C3AED),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            title: 'Offers & Hires',
                            value: '${_data.hiredCount}',
                            icon: Icons.badge_outlined,
                            color: const Color(0xFFEA580C),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Funnel Progress
                    const Text(
                      'Applicant Conversion Funnel',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          _buildFunnelStage(
                            title: '1. Applied Candidates',
                            count: _data.candidateDropoff['Applied'] ?? _data.totalApplicants,
                            total: _data.totalApplicants > 0 ? _data.totalApplicants : 1,
                            color: const Color(0xFF2563EB),
                          ),
                          const SizedBox(height: 12),
                          _buildFunnelStage(
                            title: '2. Shortlisted Candidates',
                            count: _data.candidateDropoff['Shortlisted'] ?? 0,
                            total: _data.totalApplicants > 0 ? _data.totalApplicants : 1,
                            color: const Color(0xFF0284C7),
                          ),
                          const SizedBox(height: 12),
                          _buildFunnelStage(
                            title: '3. Interviewed Candidates',
                            count: _data.candidateDropoff['Interviewed'] ?? 0,
                            total: _data.totalApplicants > 0 ? _data.totalApplicants : 1,
                            color: const Color(0xFF7C3AED),
                          ),
                          const SizedBox(height: 12),
                          _buildFunnelStage(
                            title: '4. Selected / Hired',
                            count: _data.candidateDropoff['Selected'] ?? _data.hiredCount,
                            total: _data.totalApplicants > 0 ? _data.totalApplicants : 1,
                            color: const Color(0xFF16A34A),
                          ),
                          const SizedBox(height: 12),
                          _buildFunnelStage(
                            title: '5. Rejected / Dropped Out',
                            count: _data.candidateDropoff['Rejected'] ?? 0,
                            total: _data.totalApplicants > 0 ? _data.totalApplicants : 1,
                            color: const Color(0xFFDC2626),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Job Performance breakdown
                    if (_data.jobPerformance.isNotEmpty) ...[
                      const Text(
                        'Job Posting Breakdown',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 12),
                      ..._data.jobPerformance.map((jp) {
                        final title = jp['title'] ?? jp['job_title'] ?? 'Role';
                        final applied = jp['applied'] ?? jp['applied_count'] ?? 0;
                        final hired = jp['hired'] ?? jp['selected_count'] ?? 0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFFF1F5F9),
                                child: const Icon(Icons.work, size: 18, color: Color(0xFF475569)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$title',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$applied Applicants • $hired Hires',
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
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
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildFunnelStage({
    required String title,
    required int count,
    required int total,
    required Color color,
  }) {
    final double pct = (count / total).clamp(0.0, 1.0);
    final int pctLabel = (pct * 100).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
            Text('$count ($pctLabel%)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

