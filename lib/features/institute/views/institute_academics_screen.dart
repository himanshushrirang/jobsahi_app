import 'package:flutter/material.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class InstituteAcademicsScreen extends StatefulWidget {
  const InstituteAcademicsScreen({super.key});

  @override
  State<InstituteAcademicsScreen> createState() => _InstituteAcademicsScreenState();
}

class _InstituteAcademicsScreenState extends State<InstituteAcademicsScreen> with SingleTickerProviderStateMixin {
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
          labelColor: const Color(0xFF0B537D),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: const Color(0xFF0B537D),
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: [
            Tab(text: 'Departments (${_departments.length})'),
            Tab(text: 'Courses (${_courses.length})'),
            Tab(text: 'Batches (${_batches.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0B537D)))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildList(
                  items: _departments.map((d) => {'title': d.name, 'subtitle': d.code.isNotEmpty ? 'Code: ${d.code}' : 'Department', 'icon': Icons.apartment}).toList(),
                  emptyText: 'No departments added yet',
                ),
                _buildList(
                  items: _courses.map((c) => {'title': c.name, 'subtitle': c.duration.isNotEmpty ? 'Duration: ${c.duration}' : 'Academic Course', 'icon': Icons.menu_book}).toList(),
                  emptyText: 'No courses added yet',
                ),
                _buildList(
                  items: _batches.map((b) => {'title': b.name, 'subtitle': 'Academic Batch', 'icon': Icons.groups_outlined}).toList(),
                  emptyText: 'No batches configured yet',
                ),
              ],
            ),
    );
  }

  Widget _buildList({required List<Map<String, dynamic>> items, required String emptyText}) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.layers_clear_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(emptyText, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B))),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF0B537D).withOpacity(0.1),
              child: Icon(item['icon'] as IconData, size: 20, color: const Color(0xFF0B537D)),
            ),
            title: Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(item['subtitle'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          ),
        );
      },
    );
  }
}

