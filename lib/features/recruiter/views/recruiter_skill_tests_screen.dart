import 'package:flutter/material.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';

class RecruiterSkillTestsScreen extends StatefulWidget {
  const RecruiterSkillTestsScreen({super.key});

  @override
  State<RecruiterSkillTestsScreen> createState() => _RecruiterSkillTestsScreenState();
}

class _RecruiterSkillTestsScreenState extends State<RecruiterSkillTestsScreen> {
  static const _green = Color(0xFF5C9A24);
  static const maxQuestions = 15;

  final RecruiterApiService _api = RecruiterApiService();
  List<RecruiterJob> _jobs = [];
  RecruiterJob? _job;
  List<SkillQuestion> _questions = [];
  bool _loadingJobs = true;
  bool _loadingQuestions = false;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    final jobs = await _api.getRecruiterJobs();
    if (!mounted) return;
    setState(() {
      _jobs = jobs;
      _loadingJobs = false;
      if (jobs.isNotEmpty) _job = jobs.first;
    });
    if (_job != null) _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    if (_job == null) return;
    setState(() => _loadingQuestions = true);
    final list = await _api.getSkillQuestions(_job!.id);
    if (!mounted) return;
    setState(() {
      _questions = list;
      _loadingQuestions = false;
    });
  }

  Future<void> _openForm([SkillQuestion? existing]) async {
    if (_job == null) return;
    if (existing == null && _questions.length >= maxQuestions) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 15 questions allowed for one job')),
      );
      return;
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _QuestionForm(api: _api, jobId: _job!.id, existing: existing),
    );
    if (saved == true) _loadQuestions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Skill Tests', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      floatingActionButton: _job == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add Question', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
      body: _loadingJobs
          ? const Center(child: CircularProgressIndicator(color: _green))
          : _jobs.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Post a job first. Skill test questions are attached to a job and shown to candidates who apply.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                )
              : Column(
                  children: [
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Job', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: _job?.id,
                                items: _jobs
                                    .map((j) => DropdownMenuItem(
                                          value: j.id,
                                          child: Text(j.jobTitle, overflow: TextOverflow.ellipsis),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  setState(() => _job = _jobs.firstWhere((j) => j.id == v));
                                  _loadQuestions();
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: _questions.length / maxQuestions,
                                    minHeight: 6,
                                    color: _green,
                                    backgroundColor: const Color(0xFFE2E8F0),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${_questions.length} / $maxQuestions questions',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _loadingQuestions
                          ? const Center(child: CircularProgressIndicator(color: _green))
                          : RefreshIndicator(
                              onRefresh: _loadQuestions,
                              color: _green,
                              child: _questions.isEmpty
                                  ? ListView(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      children: const [
                                        SizedBox(height: 120),
                                        Icon(Icons.quiz_outlined, size: 56, color: Color(0xFFCBD5E1)),
                                        SizedBox(height: 12),
                                        Center(
                                          child: Text('No questions for this job yet',
                                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                                        ),
                                        SizedBox(height: 6),
                                        Center(
                                          child: Text('Add up to 15 multiple-choice questions.',
                                              style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                                        ),
                                      ],
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                                      itemCount: _questions.length,
                                      itemBuilder: (_, i) => _questionCard(i + 1, _questions[i]),
                                    ),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _questionCard(int n, SkillQuestion q) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Q$n. ', style: const TextStyle(fontWeight: FontWeight.bold, color: _green)),
              Expanded(
                child: Text(q.questionText, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
              ),
              IconButton(
                onPressed: () => _openForm(q),
                icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF2563EB)),
                visualDensity: VisualDensity.compact,
                tooltip: 'Edit',
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...q.options.entries.map((e) {
            final correct = e.key == q.correctOption;
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: correct ? _green : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      e.key,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: correct ? Colors.white : const Color(0xFF475569)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      e.value,
                      style: TextStyle(
                        fontSize: 13,
                        color: correct ? _green : const Color(0xFF334155),
                        fontWeight: correct ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _QuestionForm extends StatefulWidget {
  final RecruiterApiService api;
  final String jobId;
  final SkillQuestion? existing;

  const _QuestionForm({required this.api, required this.jobId, this.existing});

  @override
  State<_QuestionForm> createState() => _QuestionFormState();
}

class _QuestionFormState extends State<_QuestionForm> {
  final _q = TextEditingController();
  final _opts = {for (final k in ['A', 'B', 'C', 'D']) k: TextEditingController()};
  String _correct = 'A';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _q.text = e.questionText;
      e.options.forEach((k, v) => _opts[k]?.text = v);
      _correct = e.correctOption.isEmpty ? 'A' : e.correctOption;
    }
  }

  @override
  void dispose() {
    _q.dispose();
    for (final c in _opts.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_q.text.trim().isEmpty || _opts.values.any((c) => c.text.trim().isEmpty)) {
      setState(() => _error = 'Question and all four options are required');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final payload = {
      'job_id': int.tryParse(widget.jobId) ?? widget.jobId,
      'question_text': _q.text.trim(),
      'option_a': _opts['A']!.text.trim(),
      'option_b': _opts['B']!.text.trim(),
      'option_c': _opts['C']!.text.trim(),
      'option_d': _opts['D']!.text.trim(),
      'correct_option': _correct,
    };
    final res = widget.existing == null
        ? await widget.api.addSkillQuestion(payload)
        : await widget.api.updateSkillQuestion(widget.existing!.id, payload);
    if (!mounted) return;
    if (res['status'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'Saved'), backgroundColor: const Color(0xFF5C9A24)),
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = res['message']?.toString() ?? 'Could not save question';
      });
    }
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.existing == null ? 'Add question' : 'Edit question',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 14),
            TextField(controller: _q, maxLines: 3, decoration: _dec('Question')),
            const SizedBox(height: 12),
            ..._opts.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Radio<String>(
                        value: e.key,
                        groupValue: _correct,
                        activeColor: const Color(0xFF5C9A24),
                        onChanged: (v) => setState(() => _correct = v ?? 'A'),
                      ),
                      Expanded(child: TextField(controller: e.value, decoration: _dec('Option ${e.key}'))),
                    ],
                  ),
                )),
            const Text('Select the radio button next to the correct answer.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5)),
            ],
            const SizedBox(height: 16),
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
                    : const Text('Save Question', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
