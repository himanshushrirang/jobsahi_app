/// Profile Builder Steps - Optimized with Reusable Components
/// Three step-based pages for profile building after authentication
/// All repetitive tasks are now handled by reusable components

library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/utils/app_constants.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../../../shared/services/location_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// Reusable Background Layer Components
class BackgroundLayers extends StatelessWidget {
  final Widget child;

  const BackgroundLayers({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background card 3 (furthest back)
        Positioned(
          top: 3,
          left: 37,
          right: 37,
          bottom: 30,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(
                AppConstants.largeBorderRadius + 4,
              ),
            ),
          ),
        ),
        // Background card 2 (middle layer)
        Positioned(
          top: 10,
          left: 27,
          right: 27,
          bottom: 10,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(
                AppConstants.largeBorderRadius + 2,
              ),
            ),
          ),
        ),
        // Main white card (foreground)
        child,
      ],
    );
  }
}

/// Reusable Header Component
class ProfileBuilderHeader extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const ProfileBuilderHeader({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            onPressed: () => context.pop(),
          ),
          const Spacer(),

          // Progress indicator
          _buildProgressIndicator(),

          const Spacer(),

          // Empty space to balance the layout
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (index) {
        final stepNumber = index + 1;
        final isFilled = stepNumber <= currentStep;

        return Row(
          children: [
            StepCircle(number: stepNumber, isFilled: isFilled),
            if (stepNumber < totalSteps)
              StepLine(isFilled: stepNumber < currentStep),
          ],
        );
      }),
    );
  }
}

/// Reusable Main Card Container
class MainCardContainer extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget content;
  final Widget? actions;

  const MainCardContainer({
    super.key,
    required this.title,
    required this.subtitle,
    required this.content,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppConstants.defaultPadding + 4),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding + 4,
        vertical: AppConstants.largePadding + 6,
      ),
      decoration: BoxDecoration(
        color: AppConstants.cardBackgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.largeBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppConstants.headingStyle.copyWith(fontSize: 20),
          ),

          const SizedBox(height: AppConstants.smallPadding),

          // Subtitle
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppConstants.captionStyle.copyWith(fontSize: 14),
          ),

          const SizedBox(height: AppConstants.largePadding),

          // Content
          Expanded(child: content),

          // Actions (if any)
          if (actions != null) ...[
            const SizedBox(height: AppConstants.defaultPadding),
            actions!,
          ],
        ],
      ),
    );
  }
}

/// Reusable Option Builder
class OptionBuilder extends StatelessWidget {
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  const OptionBuilder({
    super.key,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: AppConstants.smallPadding + 4,
        ),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? AppConstants.accentColor
                : AppConstants.borderColor.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
          color: isSelected
              ? AppConstants.accentColor.withValues(alpha: 0.1)
              : AppConstants.cardBackgroundColor,
        ),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (_) => onTap(),
              activeColor: AppConstants.accentColor,
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: AppConstants.bodyStyle.fontSize,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: AppConstants.textPrimaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable Next Button
class NextButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;

  const NextButton({
    super.key,
    required this.onPressed,
    this.text = AppConstants.nextButton,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.pressed)) {
            return AppConstants.secondaryColor.withValues(
              alpha: 0.8,
            );
          }
          if (states.contains(MaterialState.disabled)) {
            return AppConstants.secondaryColor.withValues(alpha: 0.4);
          }
          return AppConstants.secondaryColor;
        }),
        overlayColor: MaterialStateProperty.all(
          Colors.black.withValues(alpha: 0.1),
        ),
        padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(vertical: AppConstants.defaultPadding),
        ),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
          ),
        ),
      ),
      child: Text(text, style: AppConstants.buttonTextStyle),
    );
  }
}

/// Step 1: Basic Info
class ProfileBuilderStep1Screen extends StatelessWidget {
  const ProfileBuilderStep1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ProfileBuilderStep1View();
  }
}

class _ProfileBuilderStep1View extends StatefulWidget {
  const _ProfileBuilderStep1View();

  @override
  State<_ProfileBuilderStep1View> createState() =>
      _ProfileBuilderStep1ViewState();
}

class _ProfileBuilderStep1ViewState extends State<_ProfileBuilderStep1View> {
  bool _showValidationErrors = false;
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _customSkillController;
  late final TextEditingController _customEducationController;
  bool _isOtherSkillSelected = false;
  bool _isOtherEducationSelected = false;
  bool _hadKeyboard = false;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ProfileBloc>();
    bloc.add(const InitializeProfileBuilderEvent(force: true));
    _nameController = TextEditingController();
    _mobileController = TextEditingController();
    _customSkillController = TextEditingController();
    _customEducationController = TextEditingController();
  }

  void _syncControllers(ProfileBuilderState state) {
    if (_nameController.text != state.name) {
      _nameController.text = state.name;
    }
    if (_mobileController.text != state.mobile) {
      _mobileController.text = state.mobile;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<ProfileBloc>().state;
    if (state is ProfileBuilderState) {
      _syncControllers(state);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _customSkillController.dispose();
    _customEducationController.dispose();

    super.dispose();
  }

  Future<void> _pickDob(BuildContext context, DateTime? current) async {
    final now = DateTime.now();
    final initial = current ?? DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950, 1, 1),
      lastDate: DateTime(now.year - 10, 12, 31),
    );
    if (picked != null && context.mounted) {
      context.read<ProfileBloc>().add(
        UpdateProfileBuilderDobEvent(dateOfBirth: picked),
      );
    }
  }

  Widget _buildChoiceChips({
    required List<String> options,
    required String? selected,
    required void Function(String) onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: options.map((opt) {
        final isSelected = opt == selected;
        return ChoiceChip(
          label: Text(
            opt,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppConstants.textPrimaryColor,
            ),
          ),
          selected: isSelected,
          selectedColor: AppConstants.secondaryColor,
          backgroundColor: Colors.white,
          shape: StadiumBorder(
            side: BorderSide(
              color: isSelected
                  ? AppConstants.secondaryColor
                  : AppConstants.borderColor.withValues(alpha: 0.35),
            ),
          ),
          onSelected: (_) => onSelected(opt),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) =>
          current is ProfileBuilderState &&
          (previous is! ProfileBuilderState ||
              previous.name != current.name ||
              previous.mobile != current.mobile),
      listener: (context, state) {
        if (state is ProfileBuilderState) {
          _syncControllers(state);
        }
      },
      builder: (context, state) {
        final builderState = state is ProfileBuilderState
            ? state
            : const ProfileBuilderState();

        final hasKeyboard = MediaQuery.of(context).viewInsets.bottom > 0;
        if (!hasKeyboard && _hadKeyboard) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            FocusManager.instance.primaryFocus?.unfocus();
          });
        }
        _hadKeyboard = hasKeyboard;
        final education = builderState.education;
        final name = builderState.name.trim();
        final gender = builderState.gender;
        final dob = builderState.dateOfBirth;
        final skills = builderState.skills;
        final mobile = builderState.mobile.trim();

        final isEduCustom = _isOtherEducationSelected ||
            (education != null && education.trim().isNotEmpty && !AppConstants.educationList.contains(education));

        if (isEduCustom &&
            education != null &&
            education != 'Other' &&
            education.trim().isNotEmpty &&
            _customEducationController.text != education) {
          _customEducationController.text = education;
        }

        final hasOtherSkill = _isOtherSkillSelected ||
            skills.contains('Other') ||
            skills.any((s) => !AppConstants.skillsList.contains(s));

        final customSkillText = skills.firstWhere(
          (s) => !AppConstants.skillsList.contains(s) && s != 'Other',
          orElse: () => '',
        );

        if (hasOtherSkill &&
            customSkillText.isNotEmpty &&
            _customSkillController.text != customSkillText) {
          _customSkillController.text = customSkillText;
        }

        final canContinue =
            name.isNotEmpty &&
            mobile.length == 10 &&
            gender != null &&
            dob != null &&
            education != null &&
            education.isNotEmpty &&
            skills.isNotEmpty &&
            skills.length <= 5;

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            body: Container(
              decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0B537D), Colors.white, Colors.white],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: AppConstants.smallPadding + 2),

                  // Header
                  const ProfileBuilderHeader(currentStep: 1, totalSteps: 3),

                  const SizedBox(height: AppConstants.defaultPadding + 2),

                  // Main content
                  Expanded(
                    child: BackgroundLayers(
                      child: MainCardContainer(
                        title: "अपने बारे में बताएं",
                        subtitle: "आपकी जानकारी से हम बेहतर मदद कर पाएंगे",
                        content: SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 6),
                              Text(
                                'पूरा नाम (Full Name) *',
                                style: AppConstants.headingStyle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _nameController,
                                style: const TextStyle(color: Colors.black),
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  errorText: _showValidationErrors && name.isEmpty
                                      ? 'पूरा नाम आवश्यक है'
                                      : null,
                                  hintText: 'पूरा नाम दर्ज करें / Enter your full name',
                                  alignLabelWithHint: true,
                                  isDense: false,
                                  contentPadding: EdgeInsets.fromLTRB(
                                    16,
                                    22,
                                    16,
                                    14,
                                  ),
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.auto,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    gapPadding: 6,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    gapPadding: 6,
                                    borderSide: BorderSide(
                                      color: AppConstants.secondaryColor,
                                      width: 2,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    gapPadding: 6,
                                    borderSide: BorderSide(
                                      color: AppConstants.borderColor
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  floatingLabelStyle: TextStyle(
                                    color: AppConstants.secondaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onChanged: (value) {
                                  context.read<ProfileBloc>().add(
                                    UpdateProfileBuilderNameEvent(name: value),
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'संपर्क नंबर (Contact Number) *',
                                style: AppConstants.headingStyle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _mobileController,
                                style: const TextStyle(color: Colors.black),
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                                decoration: InputDecoration(
                                  errorText: _showValidationErrors &&
                                      (mobile.isEmpty || mobile.length != 10)
                                      ? 'सही मोबाइल नंबर दर्ज करें'
                                      : null,
                                  hintText: 'मोबाइल नंबर दर्ज करें / Enter mobile number',
                                  counterText: "",
                                  prefixIcon: Icon(Icons.phone),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.smallBorderRadius,
                                    ),
                                  ),
                                ),
                                onChanged: (value) {
                                  context.read<ProfileBloc>().add(
                                    UpdateProfileBuilderMobileEvent(
                                      mobile: value,
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 12),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'लिंग (Gender) *',
                                          style: AppConstants.headingStyle.copyWith(
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        DropdownButtonFormField<String>(
                                          value: (gender != null && gender.isNotEmpty) ? gender : null,
                                          isDense: true,
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          hint: const Text(
                                            'Select Gender',
                                            style: TextStyle(
                                              color: AppConstants.textSecondaryColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                          decoration: InputDecoration(
                                            errorText: _showValidationErrors && gender == null
                                                ? 'Gender चुनें'
                                                : null,
                                            contentPadding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 12,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(
                                                AppConstants.smallBorderRadius,
                                              ),
                                            ),
                                          ),
                                          items: const ['Male', 'Female', 'Other']
                                              .map(
                                                (g) => DropdownMenuItem(
                                                  value: g,
                                                  child: Text(
                                                    g,
                                                    style: TextStyle(color: Colors.black),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (v) {
                                            if (v == null) return;
                                            if (v == gender && gender != null && gender.isNotEmpty) {
                                              context.read<ProfileBloc>().add(
                                                UpdateProfileBuilderGenderEvent(
                                                  gender: '',
                                                ),
                                              );
                                              return;
                                            }
                                            context.read<ProfileBloc>().add(
                                              UpdateProfileBuilderGenderEvent(
                                                gender: v,
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'जन्म तिथि (DOB) *',
                                          style: AppConstants.headingStyle.copyWith(
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        InkWell(
                                          onTap: () => _pickDob(context, dob),
                                          child: InputDecorator(
                                            decoration: InputDecoration(
                                              isDense: true,
                                              errorText: _showValidationErrors && dob == null
                                                  ? 'DOB चुनें'
                                                  : null,
                                              contentPadding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 12,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(
                                                  AppConstants.smallBorderRadius,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              dob == null
                                                  ? 'Select Date'
                                                  : '${dob.day.toString().padLeft(2, '0')}/${dob.month.toString().padLeft(2, '0')}/${dob.year}',
                                              style: TextStyle(
                                                color: dob == null
                                                    ? AppConstants
                                                          .textSecondaryColor
                                                    : Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),
                              if (builderState.studentUniqueId != null ||
                                  builderState.instituteDepartment != null ||
                                  builderState.instituteCourse != null ||
                                  builderState.instituteBatch != null ||
                                  builderState.instituteSection != null ||
                                  builderState.enrollmentNumber != null)
                                _buildAcademicInfoCard(builderState),

                              const SizedBox(height: 12),
                              Text(
                                'शिक्षा (Education) *',
                                style: AppConstants.headingStyle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Builder(
                                builder: (context) {
                                  final hasInstituteCourse =
                                      (builderState.instituteCourse ?? '')
                                          .trim()
                                          .isNotEmpty;
                                  return GestureDetector(
                                    onTap: hasInstituteCourse
                                        ? null
                                        : () => _showEducationSelectionSheet(
                                              context,
                                            ),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        errorText: _showValidationErrors &&
                                                (education == null ||
                                                    education.isEmpty)
                                            ? 'शिक्षा चुनें / Select Education'
                                            : null,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.smallBorderRadius,
                                          ),
                                        ),
                                        suffixIcon: hasInstituteCourse
                                            ? const Icon(
                                                Icons.lock_outline,
                                                size: 18,
                                              )
                                            : const Icon(Icons.arrow_drop_down),
                                        filled: hasInstituteCourse,
                                        fillColor: hasInstituteCourse
                                            ? const Color(0xFFF8FAFC)
                                            : null,
                                      ),
                                      child: Text(
                                        education == null || education.isEmpty
                                            ? 'शिक्षा चुनें / Select Education'
                                            : education,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: education == null ||
                                                  education.isEmpty
                                              ? AppConstants.textSecondaryColor
                                              : Colors.black,
                                          fontWeight: education == null ||
                                                  education.isEmpty
                                              ? FontWeight.normal
                                              : FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (isEduCustom) ...[
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _customEducationController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    labelText: 'शिक्षा दर्ज करें / Enter Education',
                                    hintText: 'e.g. B.Sc Electronics',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.smallBorderRadius,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    context.read<ProfileBloc>().add(
                                      UpdateProfileBuilderEducationEvent(
                                        education: val.trim().isNotEmpty ? val.trim() : 'Other',
                                      ),
                                    );
                                  },
                                ),
                              ],

                              const SizedBox(height: 12),
                              Text(
                                'कौशल (Skills) *',
                                style: AppConstants.headingStyle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => _showSkillsSelectionSheet(context),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    errorText: _showValidationErrors && skills.isEmpty
                                        ? 'कम से कम 1 skill चुनें'
                                        : (_showValidationErrors && skills.length > 5
                                            ? 'अधिकतम 5 skills चुनें'
                                            : null),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.smallBorderRadius,
                                      ),
                                    ),
                                    suffixIcon: const Icon(Icons.arrow_drop_down),
                                  ),
                                  child: Text(
                                    skills.isEmpty
                                        ? 'कौशल चुनें / Select Skills'
                                        : skills.join(', '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: skills.isEmpty
                                          ? AppConstants.textSecondaryColor
                                          : Colors.black,
                                      fontWeight: skills.isEmpty
                                          ? FontWeight.normal
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                               if (hasOtherSkill) ...[
                                 const SizedBox(height: 10),
                                 TextField(
                                   controller: _customSkillController,
                                   textCapitalization: TextCapitalization.words,
                                   decoration: InputDecoration(
                                     labelText: 'कौशल का नाम दर्ज करें / Enter Skill',
                                     hintText: 'e.g. AutoCAD / CNC Operating',
                                     border: OutlineInputBorder(
                                       borderRadius: BorderRadius.circular(
                                         AppConstants.smallBorderRadius,
                                       ),
                                     ),
                                   ),
                                   onChanged: (val) {
                                     final text = val.trim();
                                     final currentSkills = List<String>.from(skills);
                                     currentSkills.removeWhere(
                                       (s) => !AppConstants.skillsList.contains(s) || s == 'Other',
                                     );
                                     if (text.isNotEmpty) {
                                       currentSkills.add(text);
                                     } else {
                                       currentSkills.add('Other');
                                     }
                                     context.read<ProfileBloc>().add(
                                       UpdateProfileBuilderSkillsEvent(skills: currentSkills),
                                     );
                                   },
                                 ),
                               ],
                            ],
                          ),
                        ),
                        actions: NextButton(
                          onPressed: () {
                            if (!canContinue) {
                              setState(() {
                                _showValidationErrors = true;
                              });
                              return;
                            }

                            context.push(AppRoutes.profileBuilderStep2);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      },
    );
  }

  void _showSkillsSelectionSheet(BuildContext context) {
    String searchQuery = '';
    final bloc = context.read<ProfileBloc>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider.value(
          value: bloc,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final builderState = context.watch<ProfileBloc>().state;
              final currentSelected = builderState is ProfileBuilderState
                  ? builderState.skills
                  : <String>[];

              final filteredSkills = AppConstants.skillsList
                  .where((skill) =>
                      skill.toLowerCase().contains(searchQuery.toLowerCase()))
                  .toList();

              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  constraints: BoxConstraints(
                    maxHeight: (MediaQuery.of(context).size.height -
                            MediaQuery.of(context).viewInsets.bottom) *
                        0.8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'कौशल चुनें (${currentSelected.length}/5)',
                            style: AppConstants.headingStyle.copyWith(fontSize: 18),
                          ),
                          Text(
                            'Max 5 skills',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search skills...',
                          prefixIcon: const Icon(Icons.search),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredSkills.length,
                          itemBuilder: (context, index) {
                            final skillName = filteredSkills[index];
                            final isChecked = skillName == 'Other'
                                ? (_isOtherSkillSelected ||
                                    currentSelected.contains('Other') ||
                                    currentSelected.any((s) => !AppConstants.skillsList.contains(s)))
                                : currentSelected.contains(skillName);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                CheckboxListTile(
                                  title: Text(
                                    skillName,
                                    style: TextStyle(
                                      color: AppConstants.textPrimaryColor,
                                      fontWeight:
                                          isChecked ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  value: isChecked,
                                  activeColor: AppConstants.secondaryColor,
                                  controlAffinity: ListTileControlAffinity.leading,
                                  onChanged: (bool? val) {
                                    final isSelected = val ?? false;
                                    setModalState(() {});
                                    if (skillName == 'Other') {
                                      setState(() {
                                        _isOtherSkillSelected = isSelected;
                                        if (!isSelected) {
                                          _customSkillController.clear();
                                        }
                                      });
                                      if (isSelected) {
                                        final customText = _customSkillController.text.trim();
                                        context.read<ProfileBloc>().add(
                                          UpdateProfileBuilderSkillsEvent(
                                            skills: [customText.isNotEmpty ? customText : 'Other'],
                                          ),
                                        );
                                      } else {
                                        context.read<ProfileBloc>().add(
                                          const UpdateProfileBuilderSkillsEvent(skills: []),
                                        );
                                      }
                                    } else {
                                      if (isSelected) {
                                        setState(() {
                                          _isOtherSkillSelected = false;
                                          _customSkillController.clear();
                                        });
                                        final updatedSkills = List<String>.from(currentSelected);
                                        updatedSkills.removeWhere(
                                          (s) => !AppConstants.skillsList.contains(s) || s == 'Other',
                                        );
                                        if (updatedSkills.length >= 5) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'अधिकतम 5 कौशल चुन सकते हैं (Max 5 skills allowed)',
                                              ),
                                              duration: Duration(seconds: 2),
                                            ),
                                          );
                                          return;
                                        }
                                        updatedSkills.add(skillName);
                                        context.read<ProfileBloc>().add(
                                          UpdateProfileBuilderSkillsEvent(skills: updatedSkills),
                                        );
                                      } else {
                                        final updatedSkills = List<String>.from(currentSelected);
                                        updatedSkills.remove(skillName);
                                        context.read<ProfileBloc>().add(
                                          UpdateProfileBuilderSkillsEvent(skills: updatedSkills),
                                        );
                                      }
                                    }
                                  },
                                ),
                                if (skillName == 'Other' && isChecked) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            autofocus: true,
                                            controller: _customSkillController,
                                            textCapitalization: TextCapitalization.words,
                                            decoration: InputDecoration(
                                              labelText: 'कौशल का नाम दर्ज करें / Enter Skill',
                                              hintText: 'e.g. AutoCAD / CNC Operating',
                                              prefixIcon: const Icon(Icons.build_outlined),
                                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                            onChanged: (val) {
                                              final text = val.trim();
                                              context.read<ProfileBloc>().add(
                                                UpdateProfileBuilderSkillsEvent(
                                                  skills: [text.isNotEmpty ? text : 'Other'],
                                                ),
                                              );
                                              setModalState(() {});
                                            },
                                            onSubmitted: (_) => Navigator.pop(context),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppConstants.secondaryColor,
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text(
                                            'Done',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.secondaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Apply / सुरक्षित करें',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAcademicInfoCard(ProfileBuilderState builderState) {
    final rows = <MapEntry<String, String?>>[
      MapEntry('Student ID', builderState.studentUniqueId),
      MapEntry('Department', builderState.instituteDepartment),
      MapEntry('Course', builderState.instituteCourse),
      MapEntry('Batch', builderState.instituteBatch),
      MapEntry('Section', builderState.instituteSection),
      MapEntry('Enrollment No.', builderState.enrollmentNumber),
    ].where((e) => (e.value ?? '').trim().isNotEmpty).toList();

    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Institute Details (Auto-filled)',
            style: AppConstants.headingStyle.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 10),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      row.key,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppConstants.textSecondaryColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.value ?? '-',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEducationSelectionSheet(BuildContext context) {
    String searchQuery = '';
    final bloc = context.read<ProfileBloc>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider.value(
          value: bloc,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final builderState = context.watch<ProfileBloc>().state;
              final currentSelected = builderState is ProfileBuilderState
                  ? builderState.education
                  : null;

              final filteredEducation = AppConstants.educationList
                  .where((edu) =>
                      edu.toLowerCase().contains(searchQuery.toLowerCase()))
                  .toList();

              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  constraints: BoxConstraints(
                    maxHeight: (MediaQuery.of(context).size.height -
                            MediaQuery.of(context).viewInsets.bottom) *
                        0.8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        'शिक्षा चुनें / Select Education',
                        style: AppConstants.headingStyle.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search education...',
                          prefixIcon: const Icon(Icons.search),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredEducation.length,
                          itemBuilder: (context, index) {
                            final eduName = filteredEducation[index];
                            final isChecked = eduName == 'Other'
                                ? (_isOtherEducationSelected ||
                                    currentSelected == 'Other' ||
                                    (currentSelected != null &&
                                        currentSelected.isNotEmpty &&
                                        !AppConstants.educationList.contains(currentSelected)))
                                : currentSelected == eduName;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ListTile(
                                  title: Text(
                                    eduName,
                                    style: TextStyle(
                                      color: AppConstants.textPrimaryColor,
                                      fontWeight:
                                          isChecked ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  trailing: isChecked
                                      ? const Icon(Icons.check, color: AppConstants.secondaryColor)
                                      : null,
                                  onTap: () {
                                    if (eduName == 'Other') {
                                      setModalState(() {
                                        _isOtherEducationSelected = !isChecked;
                                        if (isChecked) {
                                          _customEducationController.clear();
                                        }
                                      });
                                      setState(() {
                                        _isOtherEducationSelected = !isChecked;
                                        if (isChecked) {
                                          _customEducationController.clear();
                                        }
                                      });
                                      final customText = _customEducationController.text.trim();
                                      context.read<ProfileBloc>().add(
                                        UpdateProfileBuilderEducationEvent(
                                          education: isChecked
                                              ? ''
                                              : (customText.isNotEmpty ? customText : 'Other'),
                                        ),
                                      );
                                    } else {
                                      setState(() {
                                        _isOtherEducationSelected = false;
                                        _customEducationController.clear();
                                      });
                                      context.read<ProfileBloc>().add(
                                        UpdateProfileBuilderEducationEvent(
                                          education: isChecked ? '' : eduName,
                                        ),
                                      );
                                      Navigator.pop(context);
                                    }
                                  },
                                ),
                                if (eduName == 'Other' && isChecked) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            autofocus: true,
                                            controller: _customEducationController,
                                            textCapitalization: TextCapitalization.words,
                                            decoration: InputDecoration(
                                              labelText: 'शिक्षा दर्ज करें / Enter Education',
                                              hintText: 'e.g. B.Sc Electronics',
                                              prefixIcon: const Icon(Icons.school_outlined),
                                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                            onChanged: (val) {
                                              final text = val.trim();
                                              context.read<ProfileBloc>().add(
                                                UpdateProfileBuilderEducationEvent(
                                                  education: text.isNotEmpty ? text : 'Other',
                                                ),
                                              );
                                              setModalState(() {});
                                            },
                                            onSubmitted: (_) => Navigator.pop(context),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppConstants.secondaryColor,
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text(
                                            'Done',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Step 2: Roles (dynamic based on Step 1)
class ProfileBuilderStep2Screen extends StatelessWidget {
  const ProfileBuilderStep2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ProfileBuilderStep2View();
  }
}

class _ProfileBuilderStep2View extends StatefulWidget {
  const _ProfileBuilderStep2View();

  @override
  State<_ProfileBuilderStep2View> createState() =>
      _ProfileBuilderStep2ViewState();
}

class _ProfileBuilderStep2ViewState extends State<_ProfileBuilderStep2View> {
  bool _showValidationErrors = false;
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _customRoleController = TextEditingController();
  bool _isOtherRoleSelected = false;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ProfileBloc>();
    bloc.add(const InitializeProfileBuilderEvent());
    final current = bloc.state;
    final initialCompany = current is ProfileBuilderState
        ? (current.companyName ?? '')
        : '';
    final initialDesignation = current is ProfileBuilderState
        ? (current.jobTitle ?? '')
        : '';
    final initialFromDate = current is ProfileBuilderState
        ? (current.yearsOfExperience ?? '')
        : '';
    _companyController.text = initialCompany;
    _designationController.text = initialDesignation;
    _fromDateController.text = initialFromDate;
  }

  @override
  void dispose() {
    _companyController.dispose();
    _designationController.dispose();
    _fromDateController.dispose();
    _customRoleController.dispose();
    super.dispose();
  }

  void _emitWorkExperienceUpdate() {
    context.read<ProfileBloc>().add(
      UpdateProfileBuilderWorkExperienceEvent(
        companyName: _companyController.text,
        jobTitle: _designationController.text,
        yearsOfExperience: _fromDateController.text,
      ),
    );
  }

  Future<void> _pickFromDate(BuildContext context) async {
    final now = DateTime.now();
    DateTime initialDate = now;
    final raw = _fromDateController.text.trim();
    if (raw.isNotEmpty) {
      final parts = raw.split('-');
      if (parts.length == 3) {
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          initialDate = DateTime(y, m, d);
        }
      }
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1970, 1, 1),
      lastDate: now,
    );
    if (picked != null && context.mounted) {
      final formatted =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      _fromDateController.text = formatted;
      _emitWorkExperienceUpdate();
    }
  }

  Future<void> _previewResume(BuildContext context, ProfileBuilderState builderState) async {
    final file = builderState.resumeFile;
    final fileName = builderState.resumeFileName ?? file?.name ?? 'Resume';

    if (file != null && _isPdfFileName(fileName)) {
      await _showResumePdfPreview(
        context,
        fileName: fileName,
        localFile: file,
      );
      return;
    }

    if (file?.path != null && file!.path!.isNotEmpty) {
      final uri = Uri.file(file.path!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    }

    final remoteUrl = builderState.resumeDownloadUrl;
    if (remoteUrl != null && remoteUrl.isNotEmpty) {
      if (_isPdfFileName(fileName) || _isPdfFileName(remoteUrl)) {
        await _showResumePdfPreview(
          context,
          fileName: fileName,
          remoteUrl: remoteUrl,
        );
        return;
      }
      await launchUrl(
        Uri.parse(remoteUrl),
        mode: LaunchMode.externalApplication,
      );
      return;
    }

    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resume'),
        content: Text(
          builderState.resumeFileName ?? 'No resume uploaded yet. Please upload a resume first.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _pickResume(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true,
    );

    final file = result?.files.single;

    if (file != null && context.mounted) {
      context.read<ProfileBloc>().add(
        UpdateProfileBuilderResumeEvent(file: file),
      );
    }
  }

  static const _roles = <String>[
    'Mechanical',
    'Electrical',
    'Civil Trades',
    'Welder',
    'Machine Operator',
    'Electrician',
    'Computer Science',
    'Other',
  ];

  void _showRoleSelectionSheet(BuildContext context) {
    String searchQuery = '';
    final bloc = context.read<ProfileBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider.value(
          value: bloc,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final builderState = context.watch<ProfileBloc>().state;
              final currentSelected = builderState is ProfileBuilderState
                  ? builderState.selectedRoles
                  : <String>[];

              final filteredRoles = _roles
                  .where((role) =>
                      role.toLowerCase().contains(searchQuery.toLowerCase()))
                  .toList();

              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  constraints: BoxConstraints(
                    maxHeight: (MediaQuery.of(context).size.height -
                            MediaQuery.of(context).viewInsets.bottom) *
                        0.8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        'भूमिका चुनें / Select Role',
                        style: AppConstants.headingStyle.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search role...',
                          prefixIcon: const Icon(Icons.search),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredRoles.length,
                          itemBuilder: (context, index) {
                            final roleName = filteredRoles[index];
                            final isChecked = roleName == 'Other'
                                ? (_isOtherRoleSelected ||
                                    currentSelected.contains('Other') ||
                                    currentSelected.any((r) => !_roles.contains(r)))
                                : currentSelected.contains(roleName);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                CheckboxListTile(
                                  title: Text(
                                    roleName,
                                    style: TextStyle(
                                      color: AppConstants.textPrimaryColor,
                                      fontWeight:
                                          isChecked ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  value: isChecked,
                                  activeColor: AppConstants.secondaryColor,
                                  controlAffinity: ListTileControlAffinity.leading,
                                  onChanged: (bool? val) {
                                    final isSelected = val ?? false;
                                    setModalState(() {});
                                    if (roleName == 'Other') {
                                      setState(() {
                                        _isOtherRoleSelected = isSelected;
                                        if (!isSelected) {
                                          _customRoleController.clear();
                                        }
                                      });
                                      if (isSelected) {
                                        final customText = _customRoleController.text.trim();
                                        context.read<ProfileBloc>().add(
                                          UpdateProfileBuilderRolesEvent(
                                            roles: [customText.isNotEmpty ? customText : 'Other'],
                                          ),
                                        );
                                      } else {
                                        context.read<ProfileBloc>().add(
                                          const UpdateProfileBuilderRolesEvent(roles: []),
                                        );
                                      }
                                    } else {
                                      if (isSelected) {
                                        setState(() {
                                          _isOtherRoleSelected = false;
                                          _customRoleController.clear();
                                        });
                                        final updatedRoles = List<String>.from(currentSelected);
                                        updatedRoles.removeWhere((r) => !_roles.contains(r) || r == 'Other');
                                        updatedRoles.add(roleName);
                                        context.read<ProfileBloc>().add(
                                          UpdateProfileBuilderRolesEvent(roles: updatedRoles),
                                        );
                                      } else {
                                        final updatedRoles = List<String>.from(currentSelected);
                                        updatedRoles.remove(roleName);
                                        context.read<ProfileBloc>().add(
                                          UpdateProfileBuilderRolesEvent(roles: updatedRoles),
                                        );
                                      }
                                    }
                                  },
                                ),
                                if (roleName == 'Other' && isChecked) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            autofocus: true,
                                            controller: _customRoleController,
                                            textCapitalization: TextCapitalization.words,
                                            decoration: InputDecoration(
                                              labelText: 'भूमिका का नाम दर्ज करें / Enter Role',
                                              hintText: 'e.g. Fitter / Quality Engineer',
                                              prefixIcon: const Icon(Icons.work_outline),
                                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                            onChanged: (val) {
                                              final text = val.trim();
                                              context.read<ProfileBloc>().add(
                                                UpdateProfileBuilderRolesEvent(
                                                  roles: [text.isNotEmpty ? text : 'Other'],
                                                ),
                                              );
                                              setModalState(() {});
                                            },
                                            onSubmitted: (_) => Navigator.pop(context),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppConstants.secondaryColor,
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text(
                                            'Done',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.secondaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Apply / सुरक्षित करें',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) => current is ProfileBuilderState,
      listener: (context, state) {
        if (state is! ProfileBuilderState) return;
        final nextCompany = state.companyName ?? '';
        final nextDesignation = state.jobTitle ?? '';
        final nextFromDate = state.yearsOfExperience ?? '';
        if (_companyController.text != nextCompany) {
          _companyController.value = TextEditingValue(
            text: nextCompany,
            selection: TextSelection.collapsed(offset: nextCompany.length),
          );
        }
        if (_designationController.text != nextDesignation) {
          _designationController.value = TextEditingValue(
            text: nextDesignation,
            selection: TextSelection.collapsed(offset: nextDesignation.length),
          );
        }
        if (_fromDateController.text != nextFromDate) {
          _fromDateController.value = TextEditingValue(
            text: nextFromDate,
            selection: TextSelection.collapsed(offset: nextFromDate.length),
          );
        }
      },
      builder: (context, state) {
        final builderState = state is ProfileBuilderState
            ? state
            : const ProfileBuilderState();
        final exp = builderState.experienceLevel;
        final roles = builderState.selectedRoles;
        final companyName = (builderState.companyName ?? '').trim();
        final designation = (builderState.jobTitle ?? '').trim();
        final fromDate = (builderState.yearsOfExperience ?? '').trim();

        final hasOtherRole = _isOtherRoleSelected ||
            roles.contains('Other') ||
            roles.any((r) => !_roles.contains(r));

        final customRoleText = roles.firstWhere(
          (r) => !_roles.contains(r) && r != 'Other',
          orElse: () => '',
        );

        if (hasOtherRole &&
            customRoleText.isNotEmpty &&
            _customRoleController.text != customRoleText) {
          _customRoleController.text = customRoleText;
        }

        final isExperienced = exp == 'Experienced' || exp == 'अनुभवी' || exp == 'अनुभवी (Experienced)';
        final title = exp == null
            ? 'Select experience'
            : (isExperienced
                  ? 'Work experience details'
                  : 'Select your interest');

        final subtitle = exp == null
            ? 'Choose your experience first'
            : (isExperienced
                  ? 'Add company, designation and from date'
                  : 'Pick roles you are interested in');

        final canContinue =
            exp != null &&
            roles.isNotEmpty &&
            (!isExperienced ||
                (companyName.isNotEmpty &&
                    designation.isNotEmpty &&
                    fromDate.isNotEmpty));
        return WillPopScope(
          onWillPop: () async {
            context.pop();
            return false;
          },
          child: Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0B537D), Colors.white, Colors.white],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: AppConstants.smallPadding + 4),

                    // Header
                    const ProfileBuilderHeader(currentStep: 2, totalSteps: 3),

                    const SizedBox(height: AppConstants.defaultPadding + 4),

                    // Main content
                    Expanded(
                      child: BackgroundLayers(
                        child: MainCardContainer(
                          title: title,
                          subtitle: subtitle,
                          content: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // ✅ 1. EXPERIENCE LEVEL with bilingual label
                                Text(
                                  'अनुभव स्तर चुनें (Experience Level)',
                                  style: AppConstants.headingStyle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 10),

                                OptionBuilder(
                                  value: "फ्रेशर (Fresher)",
                                  isSelected: exp == "फ्रेशर" || exp == "फ्रेशर (Fresher)",
                                  onTap: () {
                                    final currentValue = (exp == "फ्रेशर" || exp == "फ्रेशर (Fresher)") ? "" : "फ्रेशर (Fresher)";
                                    context.read<ProfileBloc>().add(
                                      UpdateProfileBuilderExperienceLevelEvent(
                                        experienceLevel: currentValue,
                                      ),
                                    );
                                  },
                                ),

                                OptionBuilder(
                                  value: "अनुभवी (Experienced)",
                                  isSelected: exp == "अनुभवी" || exp == "अनुभवी (Experienced)",
                                  onTap: () {
                                    final currentValue = (exp == "अनुभवी" || exp == "अनुभवी (Experienced)") ? "" : "अनुभवी (Experienced)";
                                    context.read<ProfileBloc>().add(
                                      UpdateProfileBuilderExperienceLevelEvent(
                                        experienceLevel: currentValue,
                                      ),
                                    );
                                  },
                                ),
                                if (_showValidationErrors && exp == null)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: Text(
                                      'अनुभव चुनें',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),

                                // ✅ 3. WORK EXPERIENCE FIELDS (for experienced) with bilingual labels
                                if (isExperienced) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    'कंपनी विवरण (Company Details) *',
                                    style: AppConstants.headingStyle.copyWith(
                                      fontSize: 16,
                                      color: AppConstants.textPrimaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _companyController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: InputDecoration(
                                      labelText: 'कंपनी का नाम (Company Name)',
                                      hintText: 'कंपनी का नाम दर्ज करें / Enter company name',
                                      prefixIcon: const Icon(Icons.business),
                                      errorText: _showValidationErrors &&
                                              isExperienced &&
                                              companyName.isEmpty
                                          ? 'Company required'
                                          : null,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppConstants.smallBorderRadius,
                                        ),
                                      ),
                                    ),
                                    onChanged: (_) =>
                                        _emitWorkExperienceUpdate(),
                                  ),
                                  const SizedBox(height: 14),
                                  TextField(
                                    controller: _designationController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: InputDecoration(
                                      labelText: 'पद का नाम (Designation)',
                                      hintText: 'पद का नाम दर्ज करें / Enter designation',
                                      prefixIcon: const Icon(Icons.work),
                                      errorText: _showValidationErrors &&
                                              isExperienced &&
                                              designation.isEmpty
                                          ? 'Designation required'
                                          : null,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppConstants.smallBorderRadius,
                                        ),
                                      ),
                                    ),
                                    onChanged: (_) =>
                                        _emitWorkExperienceUpdate(),
                                  ),
                                  const SizedBox(height: 14),
                                  InkWell(
                                    onTap: () => _pickFromDate(context),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        hintText: 'कार्य आरंभ तिथि चुनें / Select from date',
                                        prefixIcon: const Icon(Icons.calendar_today),
                                        errorText: _showValidationErrors &&
                                                isExperienced &&
                                                fromDate.isEmpty
                                            ? 'From date required'
                                            : null,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.smallBorderRadius,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        _fromDateController.text.trim().isEmpty
                                            ? 'कार्य आरंभ तिथि / from date'
                                            : _fromDateController.text.trim(),
                                        style: TextStyle(
                                          color:
                                              _fromDateController.text
                                                  .trim()
                                                  .isEmpty
                                              ? AppConstants.textSecondaryColor
                                              : AppConstants.textPrimaryColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 20),

                                // ✅ 2. ROLE SELECTION - mandatory for all
                                Text(
                                  'भूमिका चुनें (Select Role) *',
                                  style: AppConstants.headingStyle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                  const SizedBox(height: 10),
                                  Builder(
                                    builder: (context) {
                                      final hasInstituteDept =
                                          (builderState.instituteDepartment ??
                                                  '')
                                              .trim()
                                              .isNotEmpty;
                                      return GestureDetector(
                                        onTap: hasInstituteDept
                                            ? null
                                            : () => _showRoleSelectionSheet(
                                                  context,
                                                ),
                                        child: InputDecorator(
                                          decoration: InputDecoration(
                                            errorText: _showValidationErrors &&
                                                    roles.isEmpty
                                                ? 'कम से कम 1 भूमिका चुनें / Select at least 1 role'
                                                : null,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppConstants.smallBorderRadius,
                                              ),
                                            ),
                                            suffixIcon: hasInstituteDept
                                                ? const Icon(
                                                    Icons.lock_outline,
                                                    size: 18,
                                                  )
                                                : const Icon(
                                                    Icons.arrow_drop_down,
                                                  ),
                                            filled: hasInstituteDept,
                                            fillColor: hasInstituteDept
                                                ? const Color(0xFFF8FAFC)
                                                : null,
                                          ),
                                          child: Text(
                                            roles.isEmpty
                                                ? 'भूमिका चुनें / Select Role'
                                                : roles.join(', '),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: roles.isEmpty
                                                  ? AppConstants
                                                      .textSecondaryColor
                                                  : Colors.black,
                                              fontWeight: roles.isEmpty
                                                  ? FontWeight.normal
                                                  : FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  if (hasOtherRole) ...[
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: _customRoleController,
                                      textCapitalization: TextCapitalization.words,
                                      decoration: InputDecoration(
                                        labelText: 'भूमिका का नाम दर्ज करें / Enter Role',
                                        hintText: 'e.g. Fitter / Quality Engineer',
                                        prefixIcon: const Icon(Icons.work_outline),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.smallBorderRadius,
                                          ),
                                        ),
                                      ),
                                      onChanged: (val) {
                                        final text = val.trim();
                                        final currentRoles = List<String>.from(roles);
                                        currentRoles.removeWhere((r) => !_roles.contains(r) || r == 'Other');
                                        if (text.isNotEmpty) {
                                          currentRoles.add(text);
                                        } else {
                                          currentRoles.add('Other');
                                        }
                                        context.read<ProfileBloc>().add(
                                          UpdateProfileBuilderRolesEvent(roles: currentRoles),
                                        );
                                      },
                                    ),
                                  ],
                                  // No separate error text - handled via InputDecorator errorText

                                // ✅ 4. MODERN RESUME UPLOAD
                                if (exp != null) ...[
                                  const SizedBox(height: 18),
                                  Text(
                                    'रिज़्यूमे अपलोड करें (Upload Resume)',
                                    style: AppConstants.headingStyle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // Modern resume upload card
                                  GestureDetector(
                                    onTap: () => _pickResume(context),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 20,
                                        horizontal: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppConstants.backgroundColor,
                                        borderRadius: BorderRadius.circular(
                                          AppConstants.smallBorderRadius,
                                        ),
                                        border: Border.all(
                                          color: AppConstants.secondaryColor
                                              .withValues(alpha: 0.3),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          // Upload icon with circle background
                                          Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              color: AppConstants.secondaryColor
                                                  .withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              builderState.resumeFileName != null
                                                  ? Icons.description
                                                  : Icons.cloud_upload_outlined,
                                              color: AppConstants.secondaryColor,
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          // File info or upload prompt
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  builderState.resumeFileName != null
                                                      ? builderState.resumeFileName!
                                                      : 'PDF, DOC or DOCX',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: builderState.resumeFileName != null
                                                        ? AppConstants.textPrimaryColor
                                                        : AppConstants.textSecondaryColor,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  builderState.resumeFileName != null
                                                      ? 'Tap to change file'
                                                      : 'Max file size: 10MB',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: AppConstants.textSecondaryColor
                                                        .withValues(alpha: 0.7),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          // Upload/Change button
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: builderState.resumeFileName != null
                                                  ? AppConstants.secondaryColor
                                                      .withValues(alpha: 0.1)
                                                  : AppConstants.secondaryColor,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              builderState.resumeFileName != null
                                                  ? 'Change'
                                                  : 'Upload',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: builderState.resumeFileName != null
                                                    ? AppConstants.secondaryColor
                                                    : Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (builderState.resumeFileName != null ||
                                      (builderState.resumeDownloadUrl ?? '')
                                          .isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton.icon(
                                          onPressed: () => _previewResume(context, builderState),
                                          icon: const Icon(Icons.visibility_outlined, size: 18),
                                          label: const Text('Preview Resume'),
                                        ),
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                          actions: NextButton(
                            onPressed: () {
                              if (!canContinue) {
                                setState(() {
                                  _showValidationErrors = true;
                                });
                                return;
                              }

                              context.push(AppRoutes.profileBuilderStep3);
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Step 3: Location (City + Locality)
class ProfileBuilderStep3Screen extends StatelessWidget {
  const ProfileBuilderStep3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ProfileBuilderStep3View();
  }
}

class _ProfileBuilderStep3View extends StatelessWidget {
  const _ProfileBuilderStep3View();

  @override
  Widget build(BuildContext context) {
    return const _ProfileBuilderStep3Body();
  }
}

class _ProfileBuilderStep3Body extends StatefulWidget {
  const _ProfileBuilderStep3Body();

  @override
  State<_ProfileBuilderStep3Body> createState() =>
      _ProfileBuilderStep3BodyState();
}

class _ProfileBuilderStep3BodyState extends State<_ProfileBuilderStep3Body> {
  final LocationService _locationService = LocationService.instance;

  bool _useCurrentLocation = false;
  bool _detectingLocation = false;

  String? _detectedCity;
  String? _detectedLocality;
  String? _detectedDisplay;

  static const _cities = <String>[
    'Pune',
    'Nagpur',
    'Mumbai',
    'Delhi',
    'Noida',
    'Gurgaon',
    'Bengaluru',
    'Hyderabad',
    'Chennai',
    'Kolkata',
    'Ahmedabad',
    'Surat',
    'Indore',
    'Jaipur',
  ];

  static const Map<String, List<String>> _localitiesByCity = {
    'Pune': ['Hinjewadi', 'Wakad', 'Hadapsar', 'Kharadi'],
    'Nagpur': ['Dharampeth', 'Sitabuldi', 'Manish Nagar'],
    'Mumbai': ['Andheri', 'Borivali', 'Dadar', 'Powai'],
    'Delhi': ['Dwarka', 'Saket', 'Rohini', 'Karol Bagh'],
    'Bengaluru': ['Whitefield', 'HSR Layout', 'Electronic City'],
    'Hyderabad': ['Hitech City', 'Gachibowli', 'Kukatpally'],
    'Chennai': ['OMR', 'T Nagar', 'Velachery'],
    'Kolkata': ['Salt Lake', 'New Town', 'Park Street'],
    'Ahmedabad': ['SG Highway', 'Navrangpura', 'Maninagar'],
    'Surat': ['Adajan', 'Vesu', 'Varachha'],
    'Indore': ['Vijay Nagar', 'Palasia', 'Rajwada'],
    'Jaipur': ['Malviya Nagar', 'Vaishali Nagar', 'Mansarovar'],
    'Noida': ['Sector 62', 'Sector 18', 'Sector 137'],
    'Gurgaon': ['DLF Phase 3', 'Sector 14', 'Udyog Vihar'],
  };

  final TextEditingController _customCityController = TextEditingController();
  final TextEditingController _customLocalityController = TextEditingController();
  bool _isOtherCitySelected = false;
  bool _isOtherLocalitySelected = false;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const InitializeProfileBuilderEvent());
  }

  @override
  void dispose() {
    _customCityController.dispose();
    _customLocalityController.dispose();
    super.dispose();
  }

  Future<void> _toggleCurrentLocation(bool enabled) async {
    if (!enabled) {
      setState(() {
        _useCurrentLocation = false;
        _detectingLocation = false;
        _detectedCity = null;
        _detectedLocality = null;
        _detectedDisplay = null;
      });
      return;
    }

    setState(() {
      _useCurrentLocation = true;
      _detectingLocation = true;
    });

    try {
      final permissionGranted = await _locationService
          .requestLocationPermission(context: context);
      if (!permissionGranted) {
        if (!mounted) return;
        setState(() {
          _useCurrentLocation = false;
          _detectingLocation = false;
        });
        return;
      }

      final locationData = await _locationService.getCurrentLocation(
        context: context,
      );
      if (locationData == null) {
        if (!mounted) return;
        setState(() {
          _useCurrentLocation = false;
          _detectingLocation = false;
        });
        return;
      }

      // Keep behavior consistent with old location-permission flow.
      // This helps profile screen show location from saved coordinates.
      try {
        await _locationService.initialize();
        await _locationService.saveLocationLocally(locationData);
        await _locationService.updateLocationOnServer(locationData);
      } catch (_) {
        // Non-blocking: even if persistence fails, continue with UI update.
      }

      final result = await _locationService.reverseGeocodeCityAndLocality(
        locationData.latitude,
        locationData.longitude,
      );

      if (!mounted) return;
      setState(() {
        _detectedCity = result.city;
        _detectedLocality = result.locality;
        _detectedDisplay = result.display;
        _detectingLocation = false;
      });

      if (result.city != null && result.city!.trim().isNotEmpty) {
        context.read<ProfileBloc>().add(
          UpdateProfileBuilderPreferredCityEvent(
            preferredCity: result.city!.trim(),
          ),
        );
      }
      if (result.locality != null && result.locality!.trim().isNotEmpty) {
        context.read<ProfileBloc>().add(
          UpdateProfileBuilderPreferredLocalityEvent(
            preferredLocality: result.locality!.trim(),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _useCurrentLocation = false;
        _detectingLocation = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) {
        if (previous is! ProfileBuilderState ||
            current is! ProfileBuilderState) {
          return false;
        }
        return previous.submitSuccess != current.submitSuccess ||
            previous.submitError != current.submitError;
      },
      listener: (context, state) {
        if (state is! ProfileBuilderState) return;

        if (state.submitSuccess) {
          context.push(AppRoutes.profileBuilderComplete);
          return;
        }

        final error = state.submitError?.trim();
        if (error != null && error.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(error)));
        }
      },
      builder: (context, state) {
        final builderState = state is ProfileBuilderState
            ? state
            : const ProfileBuilderState();
        final selectedCity = builderState.preferredCity;
        final selectedLocality = builderState.preferredLocality;
        final isSubmitting = builderState.isSubmitting;

        final sortedCities = [..._cities]..sort();
        final cityItems = [...sortedCities, 'Other'];

        final isCityCustom = _isOtherCitySelected ||
            (selectedCity != null &&
                selectedCity.trim().isNotEmpty &&
                !_cities.contains(selectedCity));

        final currentCityDropdownValue = isCityCustom
            ? 'Other'
            : ((selectedCity != null && _cities.contains(selectedCity))
                ? selectedCity
                : null);

        if (isCityCustom &&
            selectedCity != null &&
            selectedCity != 'Other' &&
            selectedCity.trim().isNotEmpty &&
            _customCityController.text != selectedCity) {
          _customCityController.text = selectedCity;
        }

        final predefinedLocalities = selectedCity != null && selectedCity.trim().isNotEmpty
            ? (_localitiesByCity[selectedCity] ?? const <String>[])
            : const <String>[];
        final sortedLocalities = [...predefinedLocalities]..sort();
        final localityItems = [...sortedLocalities, 'Other'];

        final isLocalityCustom = _isOtherLocalitySelected ||
            (selectedLocality != null &&
                selectedLocality.trim().isNotEmpty &&
                !predefinedLocalities.contains(selectedLocality));

        final currentLocalityDropdownValue = isLocalityCustom
            ? 'Other'
            : ((selectedLocality != null && predefinedLocalities.contains(selectedLocality))
                ? selectedLocality
                : null);

        if (isLocalityCustom &&
            selectedLocality != null &&
            selectedLocality != 'Other' &&
            selectedLocality.trim().isNotEmpty &&
            _customLocalityController.text != selectedLocality) {
          _customLocalityController.text = selectedLocality;
        }

        final canContinue = selectedCity != null &&
            selectedCity.trim().isNotEmpty &&
            selectedLocality != null &&
            selectedLocality.trim().isNotEmpty;

        return WillPopScope(
          onWillPop: () async {
            context.pop();
            return false;
          },
          child: Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0B537D), Colors.white, Colors.white],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: AppConstants.smallPadding + 4),
                    const ProfileBuilderHeader(currentStep: 3, totalSteps: 3),
                    const SizedBox(height: AppConstants.defaultPadding + 4),
                    Expanded(
                      child: BackgroundLayers(
                        child: MainCardContainer(
                          title: "आपकी पसंदीदा लोकेशन",
                          subtitle: "शहर और एरिया चुनें",
                          content: SingleChildScrollView(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppConstants.borderColor.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.smallBorderRadius,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.my_location,
                                        color: AppConstants.primaryColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          AppConstants.useCurrentLocation,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Switch(
                                        value: _useCurrentLocation,
                                        onChanged: _detectingLocation
                                            ? null
                                            : (v) => _toggleCurrentLocation(v),
                                        activeColor: AppConstants.secondaryColor,
                                      ),
                                    ],
                                  ),
                                ),
                                if (_detectingLocation) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: const [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'आपकी लोकेशन पता की जा रही है...',
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else if (_useCurrentLocation &&
                                    (_detectedCity != null ||
                                        _detectedLocality != null ||
                                        _detectedDisplay != null)) ...[
                                  const SizedBox(height: 10),
                                  // Best-effort human readable preview for user
                                  Text(
                                    'मिली लोकेशन: ${[_detectedLocality, _detectedCity].whereType<String>().map((e) => e.trim()).where((e) => e.isNotEmpty).join(', ')}',
                                    style: const TextStyle(
                                      color: AppConstants.textSecondaryColor,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: currentCityDropdownValue,
                                  decoration: InputDecoration(
                                    labelText: 'पसंदीदा शहर',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.smallBorderRadius,
                                      ),
                                    ),
                                  ),
                                  items: cityItems
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _useCurrentLocation
                                      ? null
                                      : (value) {
                                          if (value == null) return;
                                          if (value == 'Other') {
                                            setState(() {
                                              _isOtherCitySelected = true;
                                            });
                                            context.read<ProfileBloc>().add(
                                              UpdateProfileBuilderPreferredCityEvent(
                                                preferredCity: _customCityController.text.trim(),
                                              ),
                                            );
                                          } else {
                                            setState(() {
                                              _isOtherCitySelected = false;
                                              _customCityController.clear();
                                            });
                                            context.read<ProfileBloc>().add(
                                              UpdateProfileBuilderPreferredCityEvent(
                                                preferredCity: value,
                                              ),
                                            );
                                          }
                                        },
                                ),
                                if (isCityCustom && !_useCurrentLocation) ...[
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _customCityController,
                                    decoration: InputDecoration(
                                      labelText: 'शहर का नाम दर्ज करें / Enter City Name',
                                      hintText: 'e.g. Manjhabur',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppConstants.smallBorderRadius,
                                        ),
                                      ),
                                    ),
                                    onChanged: (val) {
                                      context.read<ProfileBloc>().add(
                                        UpdateProfileBuilderPreferredCityEvent(
                                          preferredCity: val.trim(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: currentLocalityDropdownValue,
                                  decoration: InputDecoration(
                                    labelText: 'पसंदीदा क्षेत्र',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.smallBorderRadius,
                                      ),
                                    ),
                                  ),
                                  items: localityItems
                                      .map(
                                        (l) => DropdownMenuItem(
                                          value: l,
                                          child: Text(l),
                                        ),
                                      )
                                      .toList(),
                                  onChanged:
                                      _useCurrentLocation || selectedCity == null || selectedCity.trim().isEmpty
                                      ? null
                                      : (value) {
                                          if (value == null) return;
                                          if (value == 'Other') {
                                            setState(() {
                                              _isOtherLocalitySelected = true;
                                            });
                                            context.read<ProfileBloc>().add(
                                              UpdateProfileBuilderPreferredLocalityEvent(
                                                preferredLocality: _customLocalityController.text.trim(),
                                              ),
                                            );
                                          } else {
                                            setState(() {
                                              _isOtherLocalitySelected = false;
                                              _customLocalityController.clear();
                                            });
                                            context.read<ProfileBloc>().add(
                                              UpdateProfileBuilderPreferredLocalityEvent(
                                                preferredLocality: value,
                                              ),
                                            );
                                          }
                                        },
                                ),
                                if (isLocalityCustom && !_useCurrentLocation) ...[
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _customLocalityController,
                                    decoration: InputDecoration(
                                      labelText: 'क्षेत्र का नाम दर्ज करें / Enter Area Name',
                                      hintText: 'e.g. Behrai',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppConstants.smallBorderRadius,
                                        ),
                                      ),
                                    ),
                                    onChanged: (val) {
                                      context.read<ProfileBloc>().add(
                                        UpdateProfileBuilderPreferredLocalityEvent(
                                          preferredLocality: val.trim(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                          actions: NextButton(
                            onPressed: canContinue && !isSubmitting
                                ? () {
                                    context.read<ProfileBloc>().add(
                                      const SubmitProfileBuilderEvent(),
                                    );
                                  }
                                : null,
                            text: isSubmitting ? 'Submitting...' : 'NEXT',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// ---------------- COMMON STEPPER COMPONENTS ----------------
class StepCircle extends StatelessWidget {
  final int number;
  final bool isFilled;

  const StepCircle({super.key, required this.number, required this.isFilled});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 15,
      backgroundColor: isFilled
          ? AppConstants.successColor
          : AppConstants.accentColor,
      child: Text(
        "$number",
        style: TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class StepLine extends StatelessWidget {
  final bool isFilled;

  const StepLine({super.key, required this.isFilled});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      color: isFilled
          ? AppConstants.successColor
          : AppConstants.borderColor.withValues(alpha: 0.4),
    );
  }
}

bool _isPdfFileName(String value) {
  return value.toLowerCase().endsWith('.pdf');
}

Future<String?> _localPdfPreviewUri(PlatformFile file) async {
  if (file.bytes != null && file.bytes!.isNotEmpty) {
    if (kIsWeb) {
      final encoded = base64Encode(file.bytes!);
      return 'data:application/pdf;base64,$encoded';
    }
    final dir = await getTemporaryDirectory();
    final safeName = file.name.replaceAll(RegExp(r'[^\w.\-]'), '_');
    final path = '${dir.path}/$safeName';
    await File(path).writeAsBytes(file.bytes!);
    return Uri.file(path).toString();
  }
  if (file.path != null && file.path!.isNotEmpty) {
    return Uri.file(file.path!).toString();
  }
  return null;
}

Future<void> _showResumePdfPreview(
  BuildContext context, {
  required String fileName,
  PlatformFile? localFile,
  String? remoteUrl,
}) async {
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => _ResumePdfPreviewDialog(
      fileName: fileName,
      localFile: localFile,
      remoteUrl: remoteUrl,
    ),
  );
}

class _ResumePdfPreviewDialog extends StatefulWidget {
  final String fileName;
  final PlatformFile? localFile;
  final String? remoteUrl;

  const _ResumePdfPreviewDialog({
    required this.fileName,
    this.localFile,
    this.remoteUrl,
  });

  @override
  State<_ResumePdfPreviewDialog> createState() => _ResumePdfPreviewDialogState();
}

class _ResumePdfPreviewDialogState extends State<_ResumePdfPreviewDialog> {
  WebViewController? _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initPreview();
  }

  Future<void> _initPreview() async {
    try {
      String? previewUri;
      if (widget.localFile != null) {
        previewUri = await _localPdfPreviewUri(widget.localFile!);
      } else if (widget.remoteUrl != null && widget.remoteUrl!.isNotEmpty) {
        previewUri = widget.remoteUrl;
      }

      if (previewUri == null || previewUri.isEmpty) {
        setState(() {
          _error = 'Unable to preview this resume.';
          _loading = false;
        });
        return;
      }

      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (mounted) setState(() => _loading = false);
            },
            onWebResourceError: (_) {
              if (mounted) {
                setState(() {
                  _error = 'Failed to load resume preview.';
                  _loading = false;
                });
              }
            },
          ),
        );

      if (previewUri.startsWith('data:')) {
        await controller.loadHtmlString(
          '<html><body style="margin:0"><embed src="$previewUri" type="application/pdf" width="100%" height="100%"/></body></html>',
        );
      } else if (previewUri.startsWith('http')) {
        await controller.loadRequest(Uri.parse(previewUri));
      } else {
        await controller.loadRequest(Uri.parse(previewUri));
      }

      if (mounted) {
        setState(() {
          _controller = controller;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to preview this resume.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.fileName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _error != null
                  ? Center(child: Text(_error!))
                  : Stack(
                      children: [
                        if (_controller != null)
                          WebViewWidget(controller: _controller!),
                        if (_loading)
                          const Center(child: CircularProgressIndicator()),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}