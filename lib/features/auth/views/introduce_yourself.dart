import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/common/keyboard_dismiss_wrapper.dart';
import 'package:flutter/services.dart';

/// Simple Introduce Yourself screen.
/// Currently UI-only (no backend connectivity) with a single required field.
class IntroduceYourselfScreen extends StatefulWidget {
  final String? returnPath;

  const IntroduceYourselfScreen({super.key, this.returnPath});

  @override
  State<IntroduceYourselfScreen> createState() =>
      _IntroduceYourselfScreenState();
}

class _IntroduceYourselfScreenState extends State<IntroduceYourselfScreen> {
  String? _education;
  String? _experienceType;

  final _educationController = TextEditingController();
  final _companyController = TextEditingController();
  final _bioController = TextEditingController();
  static const double _progressValue = 0.18; // ~18% filled

  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _canProceed {
    final nameOk = _nameController.text.trim().length >= 2;
    return nameOk;
  }

  // void _onNext() {
  //   if (!_canProceed) return;

  //   final nextRoute =
  //       (widget.returnPath != null && widget.returnPath!.isNotEmpty)
  //       ? widget.returnPath!
  //       : AppRoutes.createAccountPopup;
  //   context.go(nextRoute);
  // }
  void _onNext() {
    final data = {
      "name": _nameController.text.trim(),
      "education": _education,
      "education_details": _educationController.text,
      "experience_type": _experienceType,
      "company": _companyController.text,
      "bio": _bioController.text,
    };

    print(data);

    final nextRoute = widget.returnPath ?? AppRoutes.createAccountPopup;

    context.go(nextRoute);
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
                // const SizedBox(height: 16),
                // _buildProgressBar(),
                const SizedBox(height: 24),
                _buildIcon(),
                const SizedBox(height: 16),
                _buildTitle(),
                const SizedBox(height: 28),
                _buildSectionLabel('Your Name'),
                const SizedBox(height: 8),
                _buildNameField(),
                const SizedBox(height: 20),

                _buildSectionLabel('Education'),
                _buildEducationTabs(),

                if (_education != null) ...[
                  const SizedBox(height: 10),
                  _buildEducationInput(),
                ],

                const SizedBox(height: 20),

                _buildSectionLabel('Experience'),
                _buildExperienceTabs(),

                if (_experienceType == 'Experienced') ...[
                  const SizedBox(height: 10),
                  _buildCompanyInput(),
                ],

                const SizedBox(height: 20),

                _buildSectionLabel('Bio (Optional)'),
                _buildBioInput(),
                const SizedBox(height: 24),
                _buildNextButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget _buildProgressBar() {
  //   return ClipRRect(
  //     borderRadius: BorderRadius.circular(4),
  //     child: LinearProgressIndicator(
  //       value: _progressValue,
  //       minHeight: 6,
  //       backgroundColor: const Color(0xFFE8E8E8),
  //       valueColor: const AlwaysStoppedAnimation<Color>(
  //         AppConstants.successColor,
  //       ),
  //     ),
  //   );
  // }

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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildEducationTabs() {
    final options = ['10th', '12th', 'Graduate'];

    return Wrap(
      spacing: 10,
      children: options.map((e) {
        return ChoiceChip(
          label: Text(e),
          selected: _education == e,
          onSelected: (_) {
            setState(() {
              _education = e;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildEducationInput() {
    return TextFormField(
      controller: _educationController,
      decoration: InputDecoration(
        hintText: 'Enter $_education details',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildExperienceTabs() {
    final options = ['Fresher', 'Experienced'];

    return Wrap(
      spacing: 10,
      children: options.map((e) {
        return ChoiceChip(
          label: Text(e),
          selected: _experienceType == e,
          onSelected: (_) {
            setState(() {
              _experienceType = e;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildCompanyInput() {
    return TextFormField(
      controller: _companyController,
      decoration: InputDecoration(
        hintText: 'Company Name',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildBioInput() {
    return TextFormField(
      controller: _bioController,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: 'Tell us about yourself',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
}
