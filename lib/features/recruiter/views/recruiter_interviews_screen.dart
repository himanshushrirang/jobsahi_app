import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';
import 'schedule_interview_screen.dart';

class RecruiterInterviewsScreen extends StatefulWidget {
  const RecruiterInterviewsScreen({super.key});

  @override
  State<RecruiterInterviewsScreen> createState() => _RecruiterInterviewsScreenState();
}

class _RecruiterInterviewsScreenState extends State<RecruiterInterviewsScreen> {
  static const _green = Color(0xFF5C9A24);
  static const _red = Color(0xFFEF4444);
  static const _purple = Color(0xFF7C3AED);

  final RecruiterApiService _apiService = RecruiterApiService();
  List<ScheduledInterview> _interviews = [];
  List<InterviewPanelist> _panel = [];
  bool _isLoading = true;
  final List<String> _tabs = ['Upcoming', 'Completed', 'Cancelled', 'Panel Feedback'];
  String _selectedTab = 'Upcoming';

  @override
  void initState() {
    super.initState();
    _fetchAll();
  }

  Future<void> _fetchAll() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _apiService.getScheduledInterviews(),
      _apiService.getInterviewPanel(),
    ]);
    if (!mounted) return;
    setState(() {
      _interviews = (results[0] as List<ScheduledInterview>)
        ..sort((a, b) => (a.dateTime ?? DateTime(2000)).compareTo(b.dateTime ?? DateTime(2000)));
      _panel = results[1] as List<InterviewPanelist>;
      _isLoading = false;
    });
  }

  List<ScheduledInterview> get _filtered {
    switch (_selectedTab) {
      case 'Completed':
        return _interviews.where((i) => i.status == 'completed').toList().reversed.toList();
      case 'Cancelled':
        return _interviews.where((i) => i.status == 'cancelled').toList().reversed.toList();
      default:
        return _interviews.where((i) => i.isOpen).toList();
    }
  }

  ScheduledInterview? _interviewById(String id) {
    for (final i in _interviews) {
      if (i.id == id) return i;
    }
    return null;
  }

  void _toast(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: ok ? _green : _red),
    );
  }

  Future<void> _openMeetingLink(String link) async {
    if (link.isEmpty) return;
    final uri = Uri.parse(link.startsWith('http') ? link : 'https://$link');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!ok && mounted) _toast('Could not open meeting link', false);
  }

  Future<void> _setStatus(ScheduledInterview i, String status) async {
    final res = await _apiService.updateInterview({
      'interview_id': int.tryParse(i.id) ?? i.id,
      'status': status,
    });
    if (!mounted) return;
    final ok = res['status'] == true;
    _toast(ok ? 'Interview marked ${status == 'completed' ? 'completed' : 'cancelled'}' : (res['message']?.toString() ?? 'Update failed'), ok);
    if (ok) _fetchAll();
  }

  Future<void> _confirmStatus(ScheduledInterview i, String status) async {
    final label = status == 'completed' ? 'Mark as completed' : 'Cancel interview';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: Text('${i.candidateName} · ${_prettyDate(i)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: status == 'completed' ? _green : _red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (ok == true) _setStatus(i, status);
  }

  Future<void> _editInterview(ScheduledInterview i) async {
    final res = await ScheduleInterviewScreen.open(context, interview: i);
    if (res == true) _fetchAll();
  }

  Future<void> _openPanelForm({ScheduledInterview? interview, InterviewPanelist? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _PanelFeedbackSheet(
        apiService: _apiService,
        interviews: _interviews,
        interview: interview,
        existing: existing,
      ),
    );
    if (saved == true) _fetchAll();
  }

  String _prettyDate(ScheduledInterview i) {
    final dt = i.dateTime;
    if (dt == null) return i.scheduledAt;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $h:${dt.minute.toString().padLeft(2, '0')} $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final isPanel = _selectedTab == 'Panel Feedback';
    final list = _filtered;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Interviews & Panels',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: Color(0xFF64748B)), onPressed: _fetchAll),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        icon: Icon(isPanel ? Icons.rate_review_outlined : Icons.add),
        label: Text(isPanel ? 'Add Feedback' : 'Schedule', style: const TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () async {
          if (isPanel) {
            if (_interviews.isEmpty) {
              _toast('Schedule an interview first', false);
              return;
            }
            _openPanelForm();
          } else {
            final res = await ScheduleInterviewScreen.open(context);
            if (res == true) _fetchAll();
          }
        },
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _tabs.map((tab) {
                  final sel = _selectedTab == tab;
                  final count = switch (tab) {
                    'Upcoming' => _interviews.where((i) => i.isOpen).length,
                    'Completed' => _interviews.where((i) => i.status == 'completed').length,
                    'Cancelled' => _interviews.where((i) => i.status == 'cancelled').length,
                    _ => _panel.length,
                  };
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$tab ($count)'),
                      selected: sel,
                      selectedColor: _green,
                      backgroundColor: const Color(0xFFF1F5F9),
                      labelStyle: TextStyle(
                        color: sel ? Colors.white : const Color(0xFF475569),
                        fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                        fontSize: 12,
                      ),
                      onSelected: (s) {
                        if (s) setState(() => _selectedTab = tab);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: _green))
                : RefreshIndicator(
                    onRefresh: _fetchAll,
                    color: _green,
                    child: isPanel ? _buildPanelList() : _buildInterviewList(list),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _empty(IconData icon, String title, String sub) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.18),
        Icon(icon, size: 56, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        Center(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
        const SizedBox(height: 6),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(sub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
          ),
        ),
      ],
    );
  }

  Widget _buildInterviewList(List<ScheduledInterview> list) {
    if (list.isEmpty) {
      return _empty(
        Icons.event_busy_outlined,
        'No ${_selectedTab.toLowerCase()} interviews',
        _selectedTab == 'Upcoming' ? 'Tap "Schedule" or schedule from a candidate\'s profile.' : '',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: list.length,
      itemBuilder: (context, index) => _interviewCard(list[index]),
    );
  }

  Widget _interviewCard(ScheduledInterview i) {
    final feedbackCount = _panel.where((p) => p.interviewId == i.id).length;
    final statusColor = switch (i.status) {
      'completed' => _green,
      'cancelled' => _red,
      'reschedule' => const Color(0xFFB45309),
      _ => const Color(0xFF2563EB),
    };
    final past = i.isOpen && (i.dateTime?.isBefore(DateTime.now()) ?? false);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _purple.withValues(alpha: 0.1),
                child: Text(
                  i.candidateName.isNotEmpty ? i.candidateName[0].toUpperCase() : '?',
                  style: const TextStyle(color: _purple, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.candidateName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    const SizedBox(height: 2),
                    Text(_prettyDate(i), style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(i.statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(i.isOnline ? Icons.videocam_outlined : Icons.location_on_outlined, size: 16, color: const Color(0xFF64748B)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  i.isOnline
                      ? (i.platformName.isEmpty ? 'Online interview' : i.platformName)
                      : (i.location.isEmpty ? 'In-person interview' : i.location),
                  style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
                ),
              ),
              if (i.isOnline && i.interviewLink.isNotEmpty && i.isOpen)
                TextButton.icon(
                  onPressed: () => _openMeetingLink(i.interviewLink),
                  icon: const Icon(Icons.open_in_new, size: 15),
                  label: const Text('Join'),
                  style: TextButton.styleFrom(foregroundColor: _green, visualDensity: VisualDensity.compact),
                ),
            ],
          ),
          if (i.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(i.notes, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B), height: 1.4)),
          ],
          if (past) ...[
            const SizedBox(height: 8),
            const Text(
              'Interview time has passed. Mark it completed or reschedule.',
              style: TextStyle(fontSize: 12, color: Color(0xFFB45309)),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            runSpacing: 0,
            children: [
              if (i.isOpen) _action(Icons.edit_calendar_outlined, 'Reschedule', const Color(0xFF2563EB), () => _editInterview(i)),
              if (i.isOpen) _action(Icons.check_circle_outline, 'Completed', _green, () => _confirmStatus(i, 'completed')),
              if (i.isOpen) _action(Icons.cancel_outlined, 'Cancel', _red, () => _confirmStatus(i, 'cancelled')),
              if (!i.isOpen) _action(Icons.edit_outlined, 'Edit', const Color(0xFF2563EB), () => _editInterview(i)),
              _action(
                Icons.rate_review_outlined,
                feedbackCount > 0 ? 'Feedback ($feedbackCount)' : 'Add feedback',
                _purple,
                () => _openPanelForm(interview: i),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
      style: TextButton.styleFrom(foregroundColor: color, visualDensity: VisualDensity.compact),
    );
  }

  Widget _buildPanelList() {
    if (_panel.isEmpty) {
      return _empty(
        Icons.reviews_outlined,
        'No panel feedback yet',
        'Add each interviewer\'s rating and comments after an interview.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: _panel.length,
      itemBuilder: (context, index) {
        final p = _panel[index];
        final i = _interviewById(p.interviewId);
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
                  Expanded(
                    child: Text(p.panelistName, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  ),
                  Row(
                    children: List.generate(
                      5,
                      (k) => Icon(k < p.rating ? Icons.star_rounded : Icons.star_outline_rounded, size: 17, color: const Color(0xFFF59E0B)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [
                  if (i != null) i.candidateName,
                  if (p.jobTitle.isNotEmpty) p.jobTitle,
                  if (i == null) 'Interview #${p.interviewId}',
                ].join(' · '),
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              if (p.feedback.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(p.feedback, style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4)),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: _action(Icons.edit_outlined, 'Edit', const Color(0xFF2563EB), () => _openPanelForm(interview: i, existing: p)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PanelFeedbackSheet extends StatefulWidget {
  final RecruiterApiService apiService;
  final List<ScheduledInterview> interviews;
  final ScheduledInterview? interview;
  final InterviewPanelist? existing;

  const _PanelFeedbackSheet({
    required this.apiService,
    required this.interviews,
    this.interview,
    this.existing,
  });

  @override
  State<_PanelFeedbackSheet> createState() => _PanelFeedbackSheetState();
}

class _PanelFeedbackSheetState extends State<_PanelFeedbackSheet> {
  final _nameController = TextEditingController();
  final _feedbackController = TextEditingController();
  String? _interviewId;
  int _rating = 0;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _interviewId = widget.existing?.interviewId ?? widget.interview?.id;
    if (widget.existing != null) {
      _nameController.text = widget.existing!.panelistName;
      _feedbackController.text = widget.existing!.feedback;
      _rating = widget.existing!.rating;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final feedback = _feedbackController.text.trim();
    if (_interviewId == null || _interviewId!.isEmpty) {
      setState(() => _error = 'Select the interview');
      return;
    }
    if (name.isEmpty || feedback.isEmpty) {
      setState(() => _error = 'Panelist name and feedback are required');
      return;
    }
    if (_rating < 1) {
      setState(() => _error = 'Give a rating from 1 to 5');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final res = widget.existing != null
        ? await widget.apiService.updatePanelist(
            panelId: widget.existing!.id,
            panelistName: name,
            feedback: feedback,
            rating: _rating,
          )
        : await widget.apiService.addPanelist(
            interviewId: _interviewId!,
            panelistName: name,
            feedback: feedback,
            rating: _rating,
          );
    if (!mounted) return;
    if (res['status'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'Feedback saved'), backgroundColor: const Color(0xFF5C9A24)),
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = res['message']?.toString() ?? 'Could not save feedback';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockInterview = widget.existing != null || widget.interview != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.existing != null ? 'Edit panel feedback' : 'Add panel feedback',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 16),
            if (lockInterview)
              Text(
                () {
                  final match = widget.interviews.where((i) => i.id == _interviewId);
                  return match.isEmpty ? 'Interview #$_interviewId' : '${match.first.candidateName} · ${match.first.scheduledAt}';
                }(),
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _interviewId,
                isExpanded: true,
                decoration: _decoration('Interview'),
                items: widget.interviews
                    .map((i) => DropdownMenuItem(
                          value: i.id,
                          child: Text('${i.candidateName} · ${i.scheduledAt}', overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _interviewId = v),
              ),
            const SizedBox(height: 14),
            TextField(controller: _nameController, decoration: _decoration('Panelist name')),
            const SizedBox(height: 14),
            const Text('Rating', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
            Row(
              children: List.generate(
                5,
                (k) => IconButton(
                  onPressed: () => setState(() => _rating = k + 1),
                  icon: Icon(k < _rating ? Icons.star_rounded : Icons.star_outline_rounded, size: 32, color: const Color(0xFFF59E0B)),
                ),
              ),
            ),
            TextField(controller: _feedbackController, maxLines: 4, decoration: _decoration('Feedback')),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5C9A24),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Feedback', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      );
}
