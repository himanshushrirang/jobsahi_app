import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/common/keyboard_dismiss_wrapper.dart';

/// Screen shown after account creation - "Introduce yourself" form.
/// Matches the design: progress bar, icon, name, gender, education,
/// work experience, salary, WhatsApp checkbox, Next button.
class IntroduceYourselfScreen extends StatefulWidget {
  const IntroduceYourselfScreen({super.key});

  @override
  State<IntroduceYourselfScreen> createState() => _IntroduceYourselfScreenState();
}

class _IntroduceYourselfScreenState extends State<IntroduceYourselfScreen> {
  static const double _progressValue = 0.18; // ~18% filled

  final _nameController = TextEditingController();
  final _salaryController = TextEditingController();

  String? _selectedGender; // 'male' | 'female'
  String? _selectedEducation;
  String? _selectedExperience; // 'experienced' | 'fresher'
  bool _whatsAppUpdates = true;

  @override
  void dispose() {
    _nameController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  bool get _canProceed {
    final nameOk = _nameController.text.trim().length >= 2;
    return nameOk &&
        _selectedGender != null &&
        _selectedEducation != null &&
        _selectedExperience != null;
  }

  void _onNext() {
    if (!_canProceed) return;
    context.go(AppRoutes.createAccountPopup);
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissWrapper(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                _buildProgressBar(),
                const SizedBox(height: 24),
                _buildIcon(),
                const SizedBox(height: 16),
                _buildTitle(),
                const SizedBox(height: 28),
                _buildSectionLabel('Your Name'),
                const SizedBox(height: 8),
                _buildNameField(),
                const SizedBox(height: 20),
                _buildSectionLabel('Gender'),
                const SizedBox(height: 8),
                _buildGenderChips(),
                const SizedBox(height: 20),
                _buildSectionLabel('Education'),
                const SizedBox(height: 8),
                _buildEducationChips(),
                const SizedBox(height: 20),
                _buildSectionLabel('Work Experience'),
                const SizedBox(height: 8),
                _buildWorkExperienceChips(),
                const SizedBox(height: 20),
                _buildSectionLabel('Monthly Salary'),
                _buildSalarySubtitle(),
                const SizedBox(height: 8),
                _buildSalaryField(),
                const SizedBox(height: 20),
                _buildWhatsAppCheckbox(),
                const SizedBox(height: 32),
                _buildNextButton(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: _progressValue,
        minHeight: 6,
        backgroundColor: const Color(0xFFE8E8E8),
        valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.successColor),
      ),
    );
  }

  Widget _buildIcon() {
    return Center(
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0), // light orange
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.assignment_outlined,
          size: 36,
          color: Color(0xFFE65100),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Center(
      child: Text(
        'Introduce yourself',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Color(0xFF424242),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Color(0xFF424242),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        hintText: 'Full Name',
        hintStyle: const TextStyle(color: Color(0xFF9E9E9E)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppConstants.successColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppConstants.successColor),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildGenderChips() {
    return Row(
      children: [
        _buildChip(
          label: 'Male',
          emoji: '👨',
          isSelected: _selectedGender == 'male',
          onTap: () => setState(() => _selectedGender = 'male'),
        ),
        const SizedBox(width: 12),
        _buildChip(
          label: 'Female',
          emoji: '👩',
          isSelected: _selectedGender == 'female',
          onTap: () => setState(() => _selectedGender = 'female'),
        ),
      ],
    );
  }

  Widget _buildEducationChips() {
    const options = [
      'Below 10th',
      '10th Pass',
      '12th Pass',
      'Diploma',
      'Graduate',
      'Post Graduate',
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((e) {
        return _buildChip(
          label: e,
          isSelected: _selectedEducation == e,
          onTap: () => setState(() => _selectedEducation = e),
        );
      }).toList(),
    );
  }

  Widget _buildWorkExperienceChips() {
    return Row(
      children: [
        Expanded(
          child: _buildChip(
            label: 'I have experience',
            isSelected: _selectedExperience == 'experienced',
            onTap: () => setState(() => _selectedExperience = 'experienced'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildChip(
            label: 'I am a fresher',
            isSelected: _selectedExperience == 'fresher',
            onTap: () => setState(() => _selectedExperience = 'fresher'),
          ),
        ),
      ],
    );
  }

  Widget _buildSalarySubtitle() {
    return const Padding(
      padding: EdgeInsets.only(top: 2),
      child: Text(
        '(or add your last salary)',
        style: TextStyle(
          fontSize: 12,
          color: Color(0xFF9E9E9E),
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildSalaryField() {
    return TextFormField(
      controller: _salaryController,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
      ],
      decoration: InputDecoration(
        hintText: 'Eg. ₹12,000',
        hintStyle: const TextStyle(color: Color(0xFF9E9E9E)),
        suffixText: 'Per month',
        suffixStyle: const TextStyle(
          fontSize: 13,
          color: Color(0xFF757575),
        ),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildWhatsAppCheckbox() {
    return InkWell(
      onTap: () => setState(() => _whatsAppUpdates = !_whatsAppUpdates),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _whatsAppUpdates,
                onChanged: (v) => setState(() => _whatsAppUpdates = v ?? true),
                activeColor: AppConstants.successColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Get job updates on ',
              style: TextStyle(fontSize: 14, color: Color(0xFF424242)),
            ),
            const Icon(Icons.chat, size: 20, color: Color(0xFF25D366)),
            const SizedBox(width: 4),
            const Text(
              'WhatsApp',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF424242),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    final enabled = _canProceed;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: enabled ? _onNext : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled
              ? AppConstants.successColor
              : const Color(0xFFBDBDBD),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE0E0E0),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Text(
          'Next',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    String? emoji,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected
          ? AppConstants.successColor.withOpacity(0.15)
          : const Color(0xFFEEEEEE),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: isSelected
                ? Border.all(color: AppConstants.successColor, width: 1.5)
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (emoji != null) ...[
                Text(emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected
                      ? AppConstants.successColor
                      : const Color(0xFF424242),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
