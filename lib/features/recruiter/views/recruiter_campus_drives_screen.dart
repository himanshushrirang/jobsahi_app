import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class RecruiterCampusDrivesScreen extends StatefulWidget {
  const RecruiterCampusDrivesScreen({super.key});

  @override
  State<RecruiterCampusDrivesScreen> createState() => _RecruiterCampusDrivesScreenState();
}

class _RecruiterCampusDrivesScreenState extends State<RecruiterCampusDrivesScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  List<RecruiterCampusDriveMapping> _drives = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDrives();
  }

  Future<void> _loadDrives() async {
    setState(() => _isLoading = true);
    final drives = await _apiService.getCampusDriveMappings();
    if (mounted) {
      setState(() {
        _drives = drives;
        _isLoading = false;
      });
    }
  }

  void _openDriveCandidates(RecruiterCampusDriveMapping drive) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriveCandidatesScreen(drive: drive),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Campus Drive Mappings',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _loadDrives,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : _drives.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.apartment_outlined, size: 56, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No Campus Drives Assigned',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 6),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'You will see college campus drives once an institute maps recruitment roles to your organization.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDrives,
                  color: const Color(0xFF5C9A24),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _drives.length,
                    itemBuilder: (context, index) {
                      final drive = _drives[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openDriveCandidates(drive),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        drive.driveTitle,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCFCE7),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        drive.mode,
                                        style: const TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.school, size: 16, color: Color(0xFF5C9A24)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        drive.instituteName.isNotEmpty ? drive.instituteName : 'Partner Institute',
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    if (drive.city.isNotEmpty) ...[
                                      const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                                      const SizedBox(width: 4),
                                      Text(drive.city, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                      const SizedBox(width: 12),
                                    ],
                                    if (drive.driveDate.isNotEmpty) ...[
                                      const Icon(Icons.event_outlined, size: 14, color: Color(0xFF64748B)),
                                      const SizedBox(width: 4),
                                      Text(drive.driveDate, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                    ],
                                    const Spacer(),
                                    const Text(
                                      'View Students →',
                                      style: TextStyle(color: Color(0xFF5C9A24), fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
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
    );
  }
}

/// Candidates list under a specific campus drive
class DriveCandidatesScreen extends StatefulWidget {
  final RecruiterCampusDriveMapping drive;

  const DriveCandidatesScreen({super.key, required this.drive});

  @override
  State<DriveCandidatesScreen> createState() => _DriveCandidatesScreenState();
}

class _DriveCandidatesScreenState extends State<DriveCandidatesScreen> {
  final RecruiterApiService _apiService = RecruiterApiService();
  List<DriveCompanyStudent> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCandidates();
  }

  Future<void> _loadCandidates() async {
    setState(() => _isLoading = true);
    final students = await _apiService.getCampusDriveCompanyStudents(
      driveId: widget.drive.driveId,
    );
    if (mounted) {
      setState(() {
        _students = students;
        _isLoading = false;
      });
    }
  }

  void _showUpdateStatusSheet(DriveCompanyStudent student) {
    String selectedStatus = student.selectionStatus.isNotEmpty ? student.selectionStatus.toLowerCase() : 'pending';
    final joiningDateCtrl = TextEditingController(text: student.joiningDate);
    final narrationCtrl = TextEditingController(text: student.narration);
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Update Drive Selection Status',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: ['selected', 'shortlisted', 'rejected', 'pending'].contains(selectedStatus)
                    ? selectedStatus
                    : 'pending',
                decoration: InputDecoration(
                  labelText: 'Selection Status',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                items: const [
                  DropdownMenuItem(value: 'pending', child: Text('Pending Review')),
                  DropdownMenuItem(value: 'shortlisted', child: Text('Shortlisted')),
                  DropdownMenuItem(value: 'selected', child: Text('Selected / Offer Offered')),
                  DropdownMenuItem(value: 'rejected', child: Text('Not Selected / Rejected')),
                ],
                onChanged: (val) => setSheetState(() => selectedStatus = val ?? 'pending'),
              ),
              const SizedBox(height: 12),
              if (selectedStatus == 'selected') ...[
                TextField(
                  controller: joiningDateCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Expected Joining Date',
                    hintText: 'Select date',
                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      joiningDateCtrl.text =
                          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: narrationCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Remarks / Feedback',
                  hintText: 'Add notes for the student & institute placement cell',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5C9A24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          setSheetState(() => isSaving = true);
                          final ok = await _apiService.updateCampusDriveStudentStatus(
                            applicationId: student.applicationId,
                            status: selectedStatus,
                            joiningDate: joiningDateCtrl.text.trim(),
                            narration: narrationCtrl.text.trim(),
                          );
                          if (context.mounted) {
                            Navigator.pop(ctx);
                            if (ok) {
                              TopSnackBar.showSuccess(context, message: 'Status updated to ${selectedStatus.toUpperCase()}');
                              _loadCandidates();
                            } else {
                              TopSnackBar.showError(context, message: 'Failed to update student status');
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Status', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.drive.driveTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _loadCandidates,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : _students.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_search_outlined, size: 56, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No Nominated Candidates',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Candidates nominated by the college will show here.',
                        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadCandidates,
                  color: const Color(0xFF5C9A24),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _students.length,
                    itemBuilder: (context, index) {
                      final s = _students[index];
                      Color badgeBg = const Color(0xFFF1F5F9);
                      Color badgeText = const Color(0xFF475569);
                      final st = s.selectionStatus.toLowerCase();
                      if (st == 'selected') {
                        badgeBg = const Color(0xFFDCFCE7);
                        badgeText = const Color(0xFF16A34A);
                      } else if (st == 'shortlisted') {
                        badgeBg = const Color(0xFFE0F2FE);
                        badgeText = const Color(0xFF0284C7);
                      } else if (st == 'rejected') {
                        badgeBg = const Color(0xFFFEE2E2);
                        badgeText = const Color(0xFFDC2626);
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    s.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(12)),
                                  child: Text(
                                    s.selectionStatus.toUpperCase(),
                                    style: TextStyle(color: badgeText, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (s.department.isNotEmpty || s.college.isNotEmpty) ...[
                              Text(
                                [s.department, s.college].where((e) => e.isNotEmpty).join(' • '),
                                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (s.joiningDate.isNotEmpty) ...[
                              Text(
                                'Joining: ${s.joiningDate}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (s.narration.isNotEmpty) ...[
                              Text(
                                'Remarks: ${s.narration}',
                                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF5C9A24),
                                  side: const BorderSide(color: Color(0xFF5C9A24)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                ),
                                icon: const Icon(Icons.edit_note, size: 16),
                                label: const Text('Update Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                onPressed: () => _showUpdateStatusSheet(s),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

