import 'package:flutter/material.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class ScheduleInterviewScreen extends StatefulWidget {
  final RecruiterApplicant? candidate;
  final ScheduledInterview? interview;

  const ScheduleInterviewScreen({super.key, this.candidate, this.interview});

  static Future<bool?> open(
    BuildContext context, {
    RecruiterApplicant? candidate,
    ScheduledInterview? interview,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (ctx) => ScheduleInterviewScreen(candidate: candidate, interview: interview),
      ),
    );
  }

  @override
  State<ScheduleInterviewScreen> createState() => _ScheduleInterviewScreenState();
}

class _ScheduleInterviewScreenState extends State<ScheduleInterviewScreen> {
  static const _green = Color(0xFF5C9A24);
  static const _red = Color(0xFFEF4444);

  final _formKey = GlobalKey<FormState>();
  final RecruiterApiService _apiService = RecruiterApiService();

  final _locationController = TextEditingController();
  final _platformController = TextEditingController();
  final _linkController = TextEditingController();
  final _infoController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _mode = 'online';
  String _status = 'scheduled';
  bool _isSubmitting = false;
  bool _loadingApplicants = false;
  List<RecruiterApplicant> _applicants = [];
  RecruiterApplicant? _candidate;

  bool get _isEdit => widget.interview != null;

  static const _platforms = ['Google Meet', 'Zoom', 'Microsoft Teams', 'Phone Call'];
  static const Map<String, String> _statuses = {
    'scheduled': 'Scheduled',
    'reschedule': 'Rescheduled',
    'completed': 'Completed',
    'cancelled': 'Cancelled',
  };

  @override
  void initState() {
    super.initState();
    _candidate = widget.candidate;
    final i = widget.interview;
    if (i != null) {
      _mode = i.isOnline ? 'online' : 'offline';
      _status = _statuses.containsKey(i.status) ? i.status : 'scheduled';
      _locationController.text = i.location;
      _platformController.text = i.platformName;
      _linkController.text = i.interviewLink;
      _infoController.text = i.notes;
      final dt = i.dateTime;
      if (dt != null) {
        _selectedDate = DateTime(dt.year, dt.month, dt.day);
        _selectedTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
      }
    } else if (_candidate == null) {
      _loadApplicants();
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _platformController.dispose();
    _linkController.dispose();
    _infoController.dispose();
    super.dispose();
  }

  Future<void> _loadApplicants() async {
    setState(() => _loadingApplicants = true);
    final list = await _apiService.getApplicantsTyped();
    if (!mounted) return;
    setState(() {
      _applicants = list.where((a) => a.status.toLowerCase() != 'rejected').toList();
      _loadingApplicants = false;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = _isEdit && _selectedDate != null && _selectedDate!.isBefore(today) ? _selectedDate! : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate != null && !_selectedDate!.isBefore(first) ? _selectedDate! : today.add(const Duration(days: 1)),
      firstDate: first,
      lastDate: today.add(const Duration(days: 180)),
    );
    if (picked != null && mounted) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 11, minute: 0),
    );
    if (picked != null && mounted) setState(() => _selectedTime = picked);
  }

  void _toast(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: ok ? _green : _red),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEdit && _candidate == null) {
      _toast('Please select a candidate', false);
      return;
    }
    if (_selectedDate == null || _selectedTime == null) {
      _toast('Please select both date and time', false);
      return;
    }

    final d = _selectedDate!;
    final t = _selectedTime!;
    final scheduledAt =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

    if (!_isEdit && DateTime(d.year, d.month, d.day, t.hour, t.minute).isBefore(DateTime.now())) {
      _toast('Interview time must be in the future', false);
      return;
    }

    setState(() => _isSubmitting = true);

    final online = _mode == 'online';
    final Map<String, dynamic> res;
    if (_isEdit) {
      res = await _apiService.updateInterview({
        'interview_id': int.tryParse(widget.interview!.id) ?? widget.interview!.id,
        'scheduled_at': scheduledAt,
        'status': _status,
        'mode': _mode,
        'location': online ? '' : _locationController.text.trim(),
        'platform_name': online ? _platformController.text.trim() : '',
        'interview_link': online ? _linkController.text.trim() : '',
        'interview_info': _infoController.text.trim(),
      });
    } else {
      final c = _candidate!;
      res = await _apiService.scheduleInterview({
        'application_id': int.tryParse(c.applicationId) ?? c.applicationId,
        if (c.studentId.isNotEmpty) 'student_id': int.tryParse(c.studentId) ?? c.studentId,
        if (c.jobId.isNotEmpty) 'job_id': int.tryParse(c.jobId) ?? c.jobId,
        'scheduled_at': scheduledAt,
        'mode': _mode,
        if (!online) 'location': _locationController.text.trim(),
        if (online) 'platform_name': _platformController.text.trim(),
        if (online) 'interview_link': _linkController.text.trim(),
        'status': 'scheduled',
        'interview_info': _infoController.text.trim(),
      });
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    final ok = res['status'] == true;
    final existing = res['is_existing'] == true;
    _toast(
      res['message']?.toString() ??
          (ok ? (_isEdit ? 'Interview updated' : 'Interview scheduled') : 'Something went wrong'),
      ok && !existing,
    );
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Update Interview' : 'Schedule Interview',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _card(
                title: 'Candidate',
                icon: Icons.person_outline,
                children: [_candidateSection()],
              ),
              const SizedBox(height: 16),
              _card(
                title: 'Date & Time',
                icon: Icons.event_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _pickerTile(
                          icon: Icons.calendar_today,
                          text: _selectedDate == null
                              ? 'Select date'
                              : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                          empty: _selectedDate == null,
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _pickerTile(
                          icon: Icons.access_time,
                          text: _selectedTime == null ? 'Select time' : _selectedTime!.format(context),
                          empty: _selectedTime == null,
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  if (_isEdit) ...[
                    const SizedBox(height: 14),
                    _label('Status'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _statuses.entries.map((e) {
                        final sel = _status == e.key;
                        return ChoiceChip(
                          label: Text(e.value),
                          selected: sel,
                          selectedColor: _green,
                          backgroundColor: const Color(0xFFF1F5F9),
                          labelStyle: TextStyle(
                            color: sel ? Colors.white : const Color(0xFF334155),
                            fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          onSelected: (s) {
                            if (s) setState(() => _status = e.key);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _card(
                title: 'Interview Mode',
                icon: Icons.videocam_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(child: _modeButton('online', 'Online', Icons.videocam_outlined)),
                      const SizedBox(width: 12),
                      Expanded(child: _modeButton('offline', 'In person', Icons.location_on_outlined)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_mode == 'online') ...[
                    _label('Platform *'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _platforms.map((p) {
                        final sel = _platformController.text.trim().toLowerCase() == p.toLowerCase();
                        return ChoiceChip(
                          label: Text(p),
                          selected: sel,
                          selectedColor: _green,
                          backgroundColor: const Color(0xFFF1F5F9),
                          labelStyle: TextStyle(
                            color: sel ? Colors.white : const Color(0xFF334155),
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() => _platformController.text = p),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    _field(
                      controller: _platformController,
                      hint: 'Or type platform name',
                      validator: (v) => _mode == 'online' && (v == null || v.trim().isEmpty) ? 'Platform is required' : null,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    _label('Meeting link *'),
                    const SizedBox(height: 6),
                    _field(
                      controller: _linkController,
                      hint: 'https://meet.google.com/...',
                      keyboardType: TextInputType.url,
                      validator: (v) => _mode == 'online' && (v == null || v.trim().isEmpty) ? 'Meeting link is required' : null,
                    ),
                  ] else ...[
                    _label('Interview address *'),
                    const SizedBox(height: 6),
                    _field(
                      controller: _locationController,
                      hint: 'Office address, floor, landmark',
                      maxLines: 2,
                      validator: (v) => _mode == 'offline' && (v == null || v.trim().isEmpty) ? 'Address is required' : null,
                    ),
                  ],
                  const SizedBox(height: 14),
                  _label('Instructions for candidate'),
                  const SizedBox(height: 6),
                  _field(
                    controller: _infoController,
                    hint: 'Round name, documents to carry, contact person...',
                    maxLines: 3,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(
                          _isEdit ? 'Save Changes' : 'Schedule Interview',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _candidateSection() {
    if (_isEdit) {
      final i = widget.interview!;
      return _candidateTile(i.candidateName, i.jobTitle.isEmpty ? 'Interview #${i.id}' : i.jobTitle);
    }
    if (widget.candidate != null) {
      return _candidateTile(widget.candidate!.name, widget.candidate!.jobTitle);
    }
    if (_loadingApplicants) {
      return const LinearProgressIndicator(color: _green);
    }
    if (_applicants.isEmpty) {
      return const Text(
        'No applicants yet. Candidates appear here after they apply to your jobs.',
        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _candidate?.applicationId,
          hint: const Text('Select candidate'),
          items: _applicants
              .map((a) => DropdownMenuItem<String>(
                    value: a.applicationId,
                    child: Text('${a.name} · ${a.jobTitle}', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5)),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _candidate = _applicants.firstWhere((a) => a.applicationId == v)),
        ),
      ),
    );
  }

  Widget _candidateTile(String name, String sub) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: _green.withValues(alpha: 0.12),
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: const TextStyle(color: _green, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _modeButton(String value, String label, IconData icon) {
    final sel = _mode == value;
    return InkWell(
      onTap: () => setState(() => _mode = value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: sel ? _green.withValues(alpha: 0.1) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: sel ? _green : const Color(0xFFE2E8F0), width: sel ? 1.5 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: sel ? _green : const Color(0xFF64748B)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: sel ? _green : const Color(0xFF475569))),
          ],
        ),
      ),
    );
  }

  Widget _pickerTile({required IconData icon, required String text, required bool empty, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: _green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 13, color: empty ? const Color(0xFF94A3B8) : const Color(0xFF1E293B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
      );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _card({required String title, required IconData icon, required List<Widget> children}) {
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
          Row(
            children: [
              Icon(icon, size: 18, color: _green),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFF1F5F9)),
          ...children,
        ],
      ),
    );
  }
}
