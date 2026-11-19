import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class InstituteFacultyScreen extends StatefulWidget {
  const InstituteFacultyScreen({super.key});

  @override
  State<InstituteFacultyScreen> createState() => _InstituteFacultyScreenState();
}

class _InstituteFacultyScreenState extends State<InstituteFacultyScreen> {
  final InstituteApiService _apiService = InstituteApiService();
  List<FacultyMember> _facultyList = [];
  List<AcademicDepartment> _departments = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final faculty = await _apiService.getFaculty();
    final depts = await _apiService.getDepartments();
    if (mounted) {
      setState(() {
        _facultyList = faculty;
        _departments = depts;
        _isLoading = false;
      });
    }
  }

  List<FacultyMember> get _filteredFaculty {
    if (_searchQuery.isEmpty) return _facultyList;
    final q = _searchQuery.toLowerCase();
    return _facultyList.where((f) {
      return f.name.toLowerCase().contains(q) ||
          f.email.toLowerCase().contains(q) ||
          f.department.toLowerCase().contains(q) ||
          f.designation.toLowerCase().contains(q);
    }).toList();
  }

  void _showFacultySheet({FacultyMember? existing}) {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final desigCtrl = TextEditingController(text: existing?.designation ?? 'Faculty');
    String department = existing?.department ?? (_departments.isNotEmpty ? _departments.first.name : '');
    String status = existing?.status.isNotEmpty == true ? existing!.status.toLowerCase() : 'active';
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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEdit ? 'Edit Faculty Member' : 'Add Faculty Member',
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
                    labelText: 'Faculty Name *',
                    hintText: 'e.g. Dr. Rajesh Kumar',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email Address *',
                    hintText: 'e.g. rajesh.kumar@college.edu',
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
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Mobile Number',
                          hintText: 'e.g. 9876543210',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: desigCtrl,
                        decoration: InputDecoration(
                          labelText: 'Designation',
                          hintText: 'e.g. Associate Professor',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_departments.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: _departments.any((d) => d.name == department)
                        ? department
                        : _departments.first.name,
                    decoration: InputDecoration(
                      labelText: 'Department',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    items: _departments.map((d) => DropdownMenuItem(value: d.name, child: Text(d.name))).toList(),
                    onChanged: (val) => setSheetState(() => department = val ?? ''),
                  ),
                  const SizedBox(height: 12),
                ],
                DropdownButtonFormField<String>(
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
                const SizedBox(height: 24),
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
                            final email = emailCtrl.text.trim();
                            if (name.isEmpty || email.isEmpty) {
                              TopSnackBar.showError(context, message: 'Name and Email are required');
                              return;
                            }
                            setSheetState(() => isSaving = true);
                            final payload = {
                              'name': name,
                              'email': email,
                              'phone': phoneCtrl.text.trim(),
                              'designation': desigCtrl.text.trim().isNotEmpty ? desigCtrl.text.trim() : 'Faculty',
                              'department': department,
                              'status': status,
                            };

                            final Map<String, dynamic> res;
                            if (isEdit) {
                              res = await _apiService.updateFaculty(existing.id, payload);
                            } else {
                              res = await _apiService.createFaculty(payload);
                            }

                            if (context.mounted) {
                              Navigator.pop(ctx);
                              if (res['status'] == true || res['success'] == true) {
                                TopSnackBar.showSuccess(
                                  context,
                                  message: isEdit ? 'Faculty updated successfully' : 'Faculty added successfully',
                                );
                                _loadData();
                              } else {
                                TopSnackBar.showError(context, message: res['message'] ?? 'Failed to save faculty');
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(isEdit ? 'Update Faculty' : 'Save Faculty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(FacultyMember faculty) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Faculty?'),
        content: Text('Are you sure you want to remove "${faculty.name}"? This action cannot be undone.'),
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
              final res = await _apiService.deleteFaculty(faculty.id);
              if (mounted) {
                if (res['status'] == true || res['success'] == true) {
                  TopSnackBar.showSuccess(context, message: 'Faculty removed successfully');
                  _loadData();
                } else {
                  TopSnackBar.showError(context, message: res['message'] ?? 'Failed to remove faculty');
                }
              }
            },
            child: const Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredFaculty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Faculty Members',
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
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Faculty', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showFacultySheet(),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: 'Search by faculty name, department, designation...',
                prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF64748B)),
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
                : RefreshIndicator(
                    onRefresh: _loadData,
                    color: const Color(0xFF5C9A24),
                    child: filtered.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                              Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.badge_outlined, size: 54, color: Colors.grey.shade400),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No faculty members found',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Tap "+ Add Faculty" to register department instructors.',
                                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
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
                              final f = filtered[index];
                              final isActive = f.status.toLowerCase() == 'active';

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
                                          backgroundColor: const Color(0xFF5C9A24).withValues(alpha: 0.12),
                                          child: Text(
                                            f.name.isNotEmpty ? f.name[0].toUpperCase() : 'F',
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                f.name,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                                              ),
                                              Text(
                                                [
                                                  if (f.designation.isNotEmpty) f.designation,
                                                  if (f.department.isNotEmpty) f.department,
                                                ].join(' • '),
                                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                              ),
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
                                            isActive ? 'Active' : 'Inactive',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: isActive ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        if (f.email.isNotEmpty) ...[
                                          const Icon(Icons.email_outlined, size: 14, color: Color(0xFF94A3B8)),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              f.email,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                            ),
                                          ),
                                        ],
                                        if (f.phone.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          const Icon(Icons.phone_outlined, size: 14, color: Color(0xFF94A3B8)),
                                          const SizedBox(width: 4),
                                          Text(f.phone, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                        ],
                                      ],
                                    ),
                                    const Divider(height: 16, color: Color(0xFFF1F5F9)),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF5C9A24)),
                                          tooltip: 'Edit Faculty',
                                          onPressed: () => _showFacultySheet(existing: f),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFDC2626)),
                                          tooltip: 'Remove Faculty',
                                          onPressed: () => _confirmDelete(f),
                                        ),
                                      ],
                                    ),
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

