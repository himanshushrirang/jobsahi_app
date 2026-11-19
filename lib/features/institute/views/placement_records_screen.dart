import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class PlacementRecordsScreen extends StatefulWidget {
  const PlacementRecordsScreen({super.key});

  @override
  State<PlacementRecordsScreen> createState() => _PlacementRecordsScreenState();
}

class _PlacementRecordsScreenState extends State<PlacementRecordsScreen> {
  final InstituteApiService _apiService = InstituteApiService();
  List<PlacementRecord> _placements = [];
  List<InstituteStudent> _students = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedStatus = 'All';

  final List<String> _statusFilters = [
    'All',
    'Offered',
    'Joined',
    'Selected',
    'Shortlisted',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final placements = await _apiService.getPlacements();
    final students = await _apiService.getStudents();
    if (mounted) {
      setState(() {
        _placements = placements;
        _students = students;
        _isLoading = false;
      });
    }
  }

  List<PlacementRecord> get _filteredPlacements {
    return _placements.where((p) {
      final matchesSearch = _searchQuery.isEmpty ||
          p.studentName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.companyName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.jobRole.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _selectedStatus == 'All' ||
          p.status.toLowerCase() == _selectedStatus.toLowerCase();
      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _showLogPlacementSheet({PlacementRecord? existing}) {
    final isEdit = existing != null;
    String? selectedStudentId = existing != null && existing.studentId.isNotEmpty
        ? existing.studentId
        : (_students.isNotEmpty ? _students.first.id : null);
    final companyCtrl = TextEditingController(text: existing?.companyName ?? '');
    final roleCtrl = TextEditingController(text: existing?.jobRole ?? '');
    final packageCtrl = TextEditingController(text: existing?.packageLpa ?? '');
    final locationCtrl = TextEditingController(text: existing?.location ?? '');
    final joiningDateCtrl = TextEditingController(
        text: existing?.joiningDate.isNotEmpty == true && existing!.joiningDate.length >= 10
            ? existing.joiningDate.substring(0, 10)
            : (existing?.joiningDate ?? ''));
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String selectedStatus = existing?.status.isNotEmpty == true ? existing!.status : 'Offered';
    bool isSubmitting = false;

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEdit ? 'Edit Placement Offer' : 'Log Placement Offer',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_students.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: selectedStudentId,
                    decoration: InputDecoration(
                      labelText: 'Select Student *',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _students
                        .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(
                                '${s.name} (${s.rollNo.isNotEmpty ? s.rollNo : s.department})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: isEdit ? null : (val) => setSheetState(() => selectedStudentId = val),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: companyCtrl,
                  decoration: InputDecoration(
                    labelText: 'Company Name *',
                    hintText: 'e.g. Tata Consultancy Services',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: roleCtrl,
                        decoration: InputDecoration(
                          labelText: 'Job Role *',
                          hintText: 'e.g. Software Engineer',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: packageCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Package (CTC LPA)',
                          hintText: 'e.g. 7.5',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: locationCtrl,
                        decoration: InputDecoration(
                          labelText: 'Job Location',
                          hintText: 'e.g. Pune, MH',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: joiningDateCtrl,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Joining Date',
                          hintText: 'Select date',
                          suffixIcon: const Icon(Icons.calendar_today, size: 18),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            joiningDateCtrl.text =
                                '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Placement Status',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Offered', child: Text('Offered')),
                    DropdownMenuItem(value: 'Joined', child: Text('Joined / Onboarded')),
                    DropdownMenuItem(value: 'Selected', child: Text('Selected')),
                  ],
                  onChanged: (val) => setSheetState(() => selectedStatus = val ?? 'Offered'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Notes / Remarks (Optional)',
                    hintText: 'e.g. Direct offer, sign-on bonus included',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5C9A24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            if (companyCtrl.text.trim().isEmpty || roleCtrl.text.trim().isEmpty) {
                              TopSnackBar.showError(context, message: 'Company and Role are required');
                              return;
                            }
                            if (selectedStudentId == null) {
                              TopSnackBar.showError(context, message: 'Please select a student');
                              return;
                            }
                            setSheetState(() => isSubmitting = true);
                            final payload = {
                              'student_id': int.tryParse(selectedStudentId!) ?? selectedStudentId,
                              'company_name': companyCtrl.text.trim(),
                              'job_role': roleCtrl.text.trim(),
                              'package': packageCtrl.text.trim(),
                              'location': locationCtrl.text.trim(),
                              'joining_date': joiningDateCtrl.text.trim(),
                              'status': selectedStatus,
                              'notes': notesCtrl.text.trim(),
                            };

                            final Map<String, dynamic> res;
                            if (isEdit) {
                              res = await _apiService.updatePlacement(existing.id, payload);
                            } else {
                              res = await _apiService.createPlacement(payload);
                            }

                            if (context.mounted) {
                              Navigator.pop(ctx);
                              if (res['status'] == true || res['success'] == true) {
                                TopSnackBar.showSuccess(
                                  context,
                                  message: isEdit ? 'Placement updated successfully' : 'Placement logged successfully',
                                );
                                _loadData();
                              } else {
                                TopSnackBar.showError(context, message: res['message'] ?? 'Failed to save placement');
                              }
                            }
                          },
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            isEdit ? 'Update Placement' : 'Save Placement',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPlacements;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Placement Records',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF5C9A24),
        icon: const Icon(Icons.add_task, color: Colors.white),
        label: const Text('Log Placement', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _showLogPlacementSheet(),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search by student, company, role...',
                      prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF64748B)),
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Container(
                  color: Colors.white,
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _statusFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final status = _statusFilters[index];
                      final isSelected = _selectedStatus == status;
                      return ChoiceChip(
                        label: Text(status),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _selectedStatus = status),
                        selectedColor: const Color(0xFF5C9A24),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF475569),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        backgroundColor: const Color(0xFFF1F5F9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      );
                    },
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.badge_outlined, size: 56, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              const Text(
                                'No placement records found',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Tap "+ Log Placement" to record a student offer.',
                                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          color: const Color(0xFF5C9A24),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final p = filtered[index];
                              return _buildPlacementCard(p);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildPlacementCard(PlacementRecord p) {
    Color badgeBg = const Color(0xFFE0F2FE);
    Color badgeText = const Color(0xFF0284C7);
    if (p.status.toLowerCase() == 'joined') {
      badgeBg = const Color(0xFFDCFCE7);
      badgeText = const Color(0xFF16A34A);
    } else if (p.status.toLowerCase() == 'offered') {
      badgeBg = const Color(0xFFFEF3C7);
      badgeText = const Color(0xFFD97706);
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
                  p.studentName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  p.status,
                  style: TextStyle(color: badgeText, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
              if (p.isManual) ...[
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF5C9A24)),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Edit Record',
                  onPressed: () => _showLogPlacementSheet(existing: p),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.business, size: 16, color: Color(0xFF5C9A24)),
              const SizedBox(width: 6),
              Text(
                p.companyName,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
              ),
              if (p.jobRole.isNotEmpty) ...[
                const SizedBox(width: 6),
                const Text('•', style: TextStyle(color: Color(0xFF94A3B8))),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    p.jobRole,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (p.packageLpa.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '₹ ${p.packageLpa} LPA',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (p.location.isNotEmpty) ...[
                const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 2),
                Text(p.location, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(width: 8),
              ],
              if (p.joiningDate.isNotEmpty) ...[
                const Spacer(),
                const Icon(Icons.event_outlined, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 4),
                Text(
                  p.joiningDate.length > 10 ? p.joiningDate.substring(0, 10) : p.joiningDate,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
