import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class InstituteAcademicsScreen extends StatefulWidget {
  const InstituteAcademicsScreen({super.key});

  @override
  State<InstituteAcademicsScreen> createState() => _InstituteAcademicsScreenState();
}

class _InstituteAcademicsScreenState extends State<InstituteAcademicsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final InstituteApiService _apiService = InstituteApiService();

  List<AcademicDepartment> _departments = [];
  List<AcademicCourse> _courses = [];
  List<AcademicBatch> _batches = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    final depts = await _apiService.getDepartments();
    final courses = await _apiService.getCourses();
    final batches = await _apiService.getBatches();

    if (mounted) {
      setState(() {
        _departments = depts;
        _courses = courses;
        _batches = batches;
        _isLoading = false;
      });
    }
  }

  static String _currentFinancialYear([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    final startYear = d.month >= 4 ? d.year : d.year - 1;
    final endShort = (startYear + 1).toString().substring(2);
    return '$startYear-$endShort';
  }

  static int _monthsBetween(DateTime start, DateTime end) {
    if (end.isBefore(start)) return 0;
    int months = (end.year - start.year) * 12 + (end.month - start.month);
    if (end.day >= start.day) months += 1;
    return months > 0 ? months : 1;
  }

  static String _formatDurationFromMonths(int months) {
    if (months <= 0) return '';
    final years = months / 12.0;
    final fixed = years.toStringAsFixed(2);
    final trimmed = fixed.replaceAll(RegExp(r'\.?0+$'), '');
    return '$trimmed ${trimmed == '1' ? 'Year' : 'Years'}';
  }

  void _showDepartmentSheet({AcademicDepartment? existing}) {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final hodCtrl = TextEditingController(text: existing?.hod == '-' ? '' : (existing?.hod ?? ''));
    String status = existing?.status.isNotEmpty == true ? existing!.status : 'Active';
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Department' : 'Add Department',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Department Name *',
                  hintText: 'e.g. Computer Science & Engg',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hodCtrl,
                decoration: InputDecoration(
                  labelText: 'HOD Name (Optional)',
                  hintText: 'e.g. Dr. A. Sharma',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: InputDecoration(
                  labelText: 'Status',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                items: const [
                  DropdownMenuItem(value: 'Active', child: Text('Active')),
                  DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
                ],
                onChanged: (val) => setSheetState(() => status = val ?? 'Active'),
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
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) {
                            TopSnackBar.showError(context, message: 'Please enter department name');
                            return;
                          }
                          setSheetState(() => isSaving = true);
                          final Map<String, dynamic> res;
                          if (isEdit) {
                            res = await _apiService.updateDepartment(
                              id: existing.id,
                              name: name,
                              hodName: hodCtrl.text.trim(),
                              status: status,
                            );
                          } else {
                            res = await _apiService.createDepartment(
                              name: name,
                              hodName: hodCtrl.text.trim(),
                              status: status,
                            );
                          }
                          if (context.mounted) {
                            Navigator.pop(ctx);
                            if (res['status'] == true || res['success'] == true) {
                              TopSnackBar.showSuccess(
                                context,
                                message: isEdit ? 'Department updated successfully' : 'Department added successfully',
                              );
                              _loadAll();
                            } else {
                              TopSnackBar.showError(context, message: res['message'] ?? 'Failed to save department');
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(isEdit ? 'Update Department' : 'Save Department', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCourseSheet({AcademicCourse? existing}) {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.courseCode ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final limitCtrl = TextEditingController(text: (existing?.batchLimit ?? 50).toString());

    String? selectedDeptId = existing?.categoryId.isNotEmpty == true
        ? existing!.categoryId
        : (_departments.isNotEmpty ? _departments.first.id : null);
    String mode = existing?.mode.isNotEmpty == true ? existing!.mode.toLowerCase() : 'offline';
    String status = existing?.status.isNotEmpty == true ? existing!.status.toLowerCase() : 'active';

    DateTime? startDate = existing?.startDate.isNotEmpty == true
        ? DateTime.tryParse(existing!.startDate)
        : DateTime.now();
    DateTime? endDate = existing?.endDate.isNotEmpty == true
        ? DateTime.tryParse(existing!.endDate)
        : DateTime.now().add(const Duration(days: 365 * 4));

    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          String durationLabel = '';
          if (startDate != null && endDate != null) {
            final months = _monthsBetween(startDate!, endDate!);
            durationLabel = _formatDurationFromMonths(months);
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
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
                        isEdit ? 'Edit Course' : 'Add Course',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_departments.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      initialValue: selectedDeptId,
                      decoration: InputDecoration(
                        labelText: 'Select Department *',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      items: _departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                      onChanged: (val) => setSheetState(() => selectedDeptId = val),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Course Title *',
                      hintText: 'e.g. B.Tech Computer Science',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: codeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Course Code',
                            hintText: 'e.g. BT-CSE',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: limitCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Intake Capacity',
                            hintText: '50',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: startDate ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2040),
                            );
                            if (picked != null) setSheetState(() => startDate = picked);
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Start Date *',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                            child: Text(
                              startDate != null
                                  ? '${startDate!.year}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}'
                                  : 'Select',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: endDate ?? (startDate?.add(const Duration(days: 365 * 4)) ?? DateTime.now()),
                              firstDate: startDate ?? DateTime(2000),
                              lastDate: DateTime(2050),
                            );
                            if (picked != null) setSheetState(() => endDate = picked);
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'End Date *',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                            child: Text(
                              endDate != null
                                  ? '${endDate!.year}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}'
                                  : 'Select',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Calculated Duration: ${durationLabel.isNotEmpty ? durationLabel : 'Select dates'}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: mode,
                          decoration: InputDecoration(
                            labelText: 'Mode',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'offline', child: Text('Offline')),
                            DropdownMenuItem(value: 'online', child: Text('Online')),
                            DropdownMenuItem(value: 'hybrid', child: Text('Hybrid')),
                          ],
                          onChanged: (val) => setSheetState(() => mode = val ?? 'offline'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: status,
                          decoration: InputDecoration(
                            labelText: 'Status',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'active', child: Text('Active')),
                            DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                          ],
                          onChanged: (val) => setSheetState(() => status = val ?? 'active'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Description (Optional)',
                      hintText: 'Brief course syllabus or summary',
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
                              final title = titleCtrl.text.trim();
                              if (title.isEmpty) {
                                TopSnackBar.showError(context, message: 'Please enter course title');
                                return;
                              }
                              if (selectedDeptId == null || selectedDeptId!.isEmpty) {
                                TopSnackBar.showError(context, message: 'Please select a department');
                                return;
                              }
                              if (startDate == null || endDate == null) {
                                TopSnackBar.showError(context, message: 'Please select start and end dates');
                                return;
                              }

                              setSheetState(() => isSaving = true);
                              final dept = _departments.firstWhere(
                                (d) => d.id == selectedDeptId,
                                orElse: () => const AcademicDepartment(id: '', name: 'General'),
                              );
                              final startStr =
                                  '${startDate!.year}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}';
                              final endStr =
                                  '${endDate!.year}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}';
                              final months = _monthsBetween(startDate!, endDate!);
                              final dur = _formatDurationFromMonths(months);
                              final fy = _currentFinancialYear(startDate);
                              final desc = descCtrl.text.trim().isNotEmpty ? descCtrl.text.trim() : title;
                              final code = codeCtrl.text.trim().toUpperCase();

                              final payload = {
                                'title': title,
                                'course_code': code,
                                'financial_year': fy,
                                'description': desc,
                                'duration': dur,
                                'course_start_date': startStr,
                                'course_end_date': endStr,
                                'category_id': int.tryParse(selectedDeptId!) ?? selectedDeptId,
                                'department_id': int.tryParse(selectedDeptId!) ?? selectedDeptId,
                                'department_name': dept.name,
                                'category_name': dept.name,
                                'category': dept.name,
                                'batch_limit': int.tryParse(limitCtrl.text.trim()) ?? 50,
                                'fee': 0,
                                'status': status,
                                'mode': mode,
                                'tagged_skills': '',
                                'certification_allowed': 1,
                                'module_title': title,
                                'module_description': desc,
                              };

                              final Map<String, dynamic> res;
                              if (isEdit) {
                                res = await _apiService.updateCourse(existing.id, payload);
                              } else {
                                res = await _apiService.createCourse(payload);
                              }

                              if (context.mounted) {
                                Navigator.pop(ctx);
                                if (res['status'] == true || res['success'] == true) {
                                  TopSnackBar.showSuccess(
                                    context,
                                    message: isEdit ? 'Course updated successfully' : 'Course created successfully',
                                  );
                                  _loadAll();
                                } else {
                                  TopSnackBar.showError(context, message: res['message'] ?? 'Failed to save course');
                                }
                              }
                            },
                      child: isSaving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(isEdit ? 'Update Course' : 'Save Course', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showBatchSheet({AcademicBatch? existing}) {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    String? selectedCourseId = existing?.courseId.isNotEmpty == true
        ? existing!.courseId
        : (_courses.isNotEmpty ? _courses.first.id : null);
    String selectedSlot = existing?.timeSlot.isNotEmpty == true ? existing!.timeSlot : 'Morning';
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Batch' : 'Add Batch',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_courses.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: selectedCourseId,
                  decoration: InputDecoration(
                    labelText: 'Select Course *',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  items: _courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (val) => setSheetState(() => selectedCourseId = val),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Batch Name *',
                  hintText: 'e.g. 2022-2026 A',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedSlot,
                decoration: InputDecoration(
                  labelText: 'Time Slot *',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                items: const [
                  DropdownMenuItem(value: 'Morning', child: Text('Morning')),
                  DropdownMenuItem(value: 'Afternoon', child: Text('Afternoon')),
                  DropdownMenuItem(value: 'Evening', child: Text('Evening')),
                ],
                onChanged: (val) => setSheetState(() => selectedSlot = val ?? 'Morning'),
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
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) {
                            TopSnackBar.showError(context, message: 'Please enter batch name');
                            return;
                          }
                          if (selectedCourseId == null || selectedCourseId!.isEmpty) {
                            TopSnackBar.showError(context, message: 'Please select a course');
                            return;
                          }

                          setSheetState(() => isSaving = true);
                          final course = _courses.firstWhere(
                            (c) => c.id == selectedCourseId,
                            orElse: () => const AcademicCourse(id: '', name: ''),
                          );

                          final now = DateTime.now();
                          final startDate = course.startDate.isNotEmpty
                              ? course.startDate
                              : '${now.year}-08-01';
                          final endDate = course.endDate.isNotEmpty
                              ? course.endDate
                              : '${now.year + 4}-06-30';

                          final payload = {
                            'course_id': int.tryParse(selectedCourseId!) ?? 0,
                            'name': name,
                            'batch_time_slot': selectedSlot,
                            'start_date': startDate,
                            'end_date': endDate,
                          };

                          final Map<String, dynamic> res;
                          if (isEdit) {
                            res = await _apiService.updateBatch(existing.id, payload);
                          } else {
                            res = await _apiService.createBatch(payload);
                          }

                          if (context.mounted) {
                            Navigator.pop(ctx);
                            if (res['status'] == true || res['success'] == true) {
                              TopSnackBar.showSuccess(
                                context,
                                message: isEdit ? 'Batch updated successfully' : 'Batch created successfully',
                              );
                              _loadAll();
                            } else {
                              TopSnackBar.showError(context, message: res['message'] ?? 'Failed to save batch');
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(isEdit ? 'Update Batch' : 'Save Batch', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete({required String type, required String id, required String title}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete $type?'),
        content: Text('Are you sure you want to delete "$title"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final Map<String, dynamic> res;
              if (type == 'Department') {
                res = await _apiService.deleteDepartmentWithMessage(id);
              } else {
                res = await _apiService.deleteCourseWithMessage(id);
              }
              if (mounted) {
                if (res['status'] == true || res['success'] == true) {
                  TopSnackBar.showSuccess(context, message: '$type deleted successfully');
                  _loadAll();
                } else {
                  TopSnackBar.showError(context, message: res['message'] ?? 'Failed to delete $type');
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Academic Structure',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _loadAll,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF5C9A24),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: const Color(0xFF5C9A24),
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: [
            Tab(text: 'Departments (${_departments.length})'),
            Tab(text: 'Courses (${_courses.length})'),
            Tab(text: 'Batches (${_batches.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF5C9A24),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Academic', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const CircleAvatar(backgroundColor: Color(0xFFEAF8EE), child: Icon(Icons.apartment, color: Color(0xFF5C9A24))),
                    title: const Text('Add Department', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Academic department or faculty'),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showDepartmentSheet();
                    },
                  ),
                  ListTile(
                    leading: const CircleAvatar(backgroundColor: Color(0xFFEFF6FF), child: Icon(Icons.menu_book, color: Color(0xFF2563EB))),
                    title: const Text('Add Course', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Degree / Diploma / Program'),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showCourseSheet();
                    },
                  ),
                  ListTile(
                    leading: const CircleAvatar(backgroundColor: Color(0xFFF3E8FF), child: Icon(Icons.groups_outlined, color: Color(0xFF9333EA))),
                    title: const Text('Add Batch', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Year group or academic section'),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showBatchSheet();
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          );
        },
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDepartmentList(),
                _buildCourseList(),
                _buildBatchList(),
              ],
            ),
    );
  }

  Widget _buildDepartmentList() {
    if (_departments.isEmpty) {
      return _buildEmptyState('No departments found. Tap + Add Academic to create one.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _departments.length,
      itemBuilder: (context, index) {
        final d = _departments[index];
        final isActive = d.status.toLowerCase() == 'active';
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
                    backgroundColor: const Color(0xFF5C9A24).withValues(alpha: 0.1),
                    child: const Icon(Icons.apartment, size: 20, color: Color(0xFF5C9A24)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                        if (d.hod.isNotEmpty && d.hod != '-') ...[
                          const SizedBox(height: 2),
                          Text('HOD: ${d.hod}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      d.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isActive ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('${d.courses} Courses', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                  const SizedBox(width: 12),
                  Text('${d.students} Students', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF5C9A24)),
                    tooltip: 'Edit Department',
                    onPressed: () => _showDepartmentSheet(existing: d),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFFDC2626)),
                    tooltip: 'Delete Department',
                    onPressed: () => _confirmDelete(type: 'Department', id: d.id, title: d.name),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCourseList() {
    if (_courses.isEmpty) {
      return _buildEmptyState('No courses created yet. Tap + Add Academic to add one.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final c = _courses[index];
        final isActive = c.status.toLowerCase() == 'active';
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
                    backgroundColor: const Color(0xFF2563EB).withValues(alpha: 0.1),
                    child: const Icon(Icons.menu_book, size: 20, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                        if (c.categoryName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(c.categoryName, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      c.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isActive ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (c.duration.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(c.duration, style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                        if (c.mode.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(c.mode.toUpperCase(), style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF5C9A24)),
                    tooltip: 'Edit Course',
                    onPressed: () => _showCourseSheet(existing: c),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFFDC2626)),
                    tooltip: 'Delete Course',
                    onPressed: () => _confirmDelete(type: 'Course', id: c.id, title: c.name),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBatchList() {
    if (_batches.isEmpty) {
      return _buildEmptyState('No batches configured yet. Tap + Add Academic to add one.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _batches.length,
      itemBuilder: (context, index) {
        final b = _batches[index];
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
                    backgroundColor: const Color(0xFF9333EA).withValues(alpha: 0.1),
                    child: const Icon(Icons.groups_outlined, size: 20, color: Color(0xFF9333EA)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                        if (b.courseTitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(b.courseTitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        ],
                      ],
                    ),
                  ),
                  if (b.timeSlot.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF5FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        b.timeSlot,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF9333EA)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('${b.studentCount} Enrolled Students', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF5C9A24)),
                    tooltip: 'Edit Batch',
                    onPressed: () => _showBatchSheet(existing: b),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.layers_clear_outlined, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B))),
          ),
        ],
      ),
    );
  }
}
