/// Profile Builder Steps - Optimized with Reusable Components
/// Three step-based pages for profile building after authentication
/// All repetitive tasks are now handled by reusable components

library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_constants.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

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
            // onPressed: () {
            //   final location = GoRouter.of(context).location;

            //   // STEP 3 → STEP 2
            //   if (location.contains('step3')) {
            //     context.go(
            //       // '${AppRoutes.profileBuilderStep2}?selectedJobType=${Uri.encodeComponent('')}',
            //       '${AppRoutes.profileBuilderStep2}?selectedJobType=${Uri.encodeComponent(selectedJobType)}',
            //     );
            //   }
            //   // STEP 2 → STEP 1
            //   else if (location.contains('step2')) {
            //     context.go(AppRoutes.profileBuilderStep1);
            //   }
            //   // STEP 1 → BACK
            //   else {
            //     context.pop();
            //   }
            // },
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
      style: ElevatedButton.styleFrom(
        backgroundColor: AppConstants.secondaryColor,
        padding: const EdgeInsets.symmetric(
          vertical: AppConstants.defaultPadding,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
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
  State<_ProfileBuilderStep1View> createState() => _ProfileBuilderStep1ViewState();
}

class _ProfileBuilderStep1ViewState extends State<_ProfileBuilderStep1View> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ProfileBloc>();
    final current = bloc.state;
    final initialName =
        current is ProfileBuilderState ? current.name : '';
    _nameController = TextEditingController(text: initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Widget _buildChoiceChips({
    required List<String> options,
    required String? selected,
    required void Function(String) onSelected,
  }) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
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
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final builderState =
            state is ProfileBuilderState ? state : const ProfileBuilderState();
        final education = builderState.education;
        final experienceLevel = builderState.experienceLevel;
        final name = builderState.name.trim();
        final canContinue =
            name.isNotEmpty && education != null && experienceLevel != null;

        return Scaffold(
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
                  const ProfileBuilderHeader(currentStep: 1, totalSteps: 3),

                  const SizedBox(height: AppConstants.defaultPadding + 4),

                  // Main content
                  Expanded(
                    child: BackgroundLayers(
                      child: MainCardContainer(
                        title: "Tell us about you",
                        subtitle: "Basic details to personalize your journey",
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: 'Full Name',
                                hintText: 'Enter your full name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.smallBorderRadius,
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                context.read<ProfileBloc>().add(
                                      UpdateProfileBuilderNameEvent(name: value),
                                    );
                              },
                            ),
                            const SizedBox(height: 16),

                            Text(
                              'Education',
                              style: AppConstants.headingStyle.copyWith(
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildChoiceChips(
                              options: const ['10th', '12th', 'Graduate'],
                              selected: education,
                              onSelected: (v) => context.read<ProfileBloc>().add(
                                    UpdateProfileBuilderEducationEvent(
                                      education: v,
                                    ),
                                  ),
                            ),

                            const SizedBox(height: 18),
                            Text(
                              'Experience Level',
                              style: AppConstants.headingStyle.copyWith(
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildChoiceChips(
                              options: const ['Fresher', 'Experienced'],
                              selected: experienceLevel,
                              onSelected: (v) => context.read<ProfileBloc>().add(
                                    UpdateProfileBuilderExperienceLevelEvent(
                                      experienceLevel: v,
                                    ),
                                  ),
                            ),
                            const Spacer(),
                          ],
                        ),
                        actions: NextButton(
                          onPressed: canContinue
                              ? () {
                                  context.push(AppRoutes.profileBuilderStep2);
                                }
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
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

class _ProfileBuilderStep2View extends StatelessWidget {
  const _ProfileBuilderStep2View();

  static const _roles = <String>[
    'Customer Support',
    'Data Entry',
    'Field Sales',
    'Retail Sales',
    'Delivery',
    'Telecalling',
  ];

  Widget _roleChip(
    BuildContext context, {
    required String role,
    required bool isSelected,
  }) {
    return FilterChip(
      label: Text(role),
      selected: isSelected,
      selectedColor: AppConstants.secondaryColor.withValues(alpha: 0.15),
      checkmarkColor: AppConstants.secondaryColor,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: AppConstants.textPrimaryColor,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected
              ? AppConstants.secondaryColor
              : AppConstants.borderColor.withValues(alpha: 0.35),
        ),
      ),
      onSelected: (v) {
        context.read<ProfileBloc>().add(
              ToggleProfileBuilderRoleEvent(role: role, isSelected: v),
            );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final builderState =
            state is ProfileBuilderState ? state : const ProfileBuilderState();
        final exp = builderState.experienceLevel;
        final roles = builderState.selectedRoles;
        final companyType = builderState.companyType;

        final isExperienced = exp == 'Experienced';
        final title = isExperienced ? 'Select role' : 'Select your interest';
        final subtitle = isExperienced
            ? 'Pick one or more roles and your company type'
            : 'Pick one or more roles you are interested in';

        final canContinue = roles.isNotEmpty && (!isExperienced || companyType != null);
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
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: _roles
                                      .map(
                                        (r) => _roleChip(
                                          context,
                                          role: r,
                                          isSelected: roles.contains(r),
                                        ),
                                      )
                                      .toList(),
                                ),
                                if (isExperienced) ...[
                                  const SizedBox(height: 18),
                                  Text(
                                    'Company Type',
                                    style: AppConstants.headingStyle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  OptionBuilder(
                                    value: 'Startup',
                                    isSelected: companyType == 'Startup',
                                    onTap: () => context.read<ProfileBloc>().add(
                                          const UpdateProfileBuilderCompanyTypeEvent(
                                            companyType: 'Startup',
                                          ),
                                        ),
                                  ),
                                  OptionBuilder(
                                    value: 'MNC',
                                    isSelected: companyType == 'MNC',
                                    onTap: () => context.read<ProfileBloc>().add(
                                          const UpdateProfileBuilderCompanyTypeEvent(
                                            companyType: 'MNC',
                                          ),
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          actions: NextButton(
                            onPressed: canContinue
                                ? () {
                                    context.push(AppRoutes.profileBuilderStep3);
                                  }
                                : null,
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final builderState =
            state is ProfileBuilderState ? state : const ProfileBuilderState();
        final city = builderState.preferredCity;
        final locality = builderState.preferredLocality;
        final localities = city != null ? (_localitiesByCity[city] ?? <String>[]) : <String>[];

        final canContinue = city != null && locality != null;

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
                    const ProfileBuilderHeader(currentStep: 3, totalSteps: 3),

                    const SizedBox(height: AppConstants.defaultPadding + 4),

                    // Main content
                    Expanded(
                      child: BackgroundLayers(
                        child: MainCardContainer(
                          title: "Your preferred location",
                          subtitle: "Choose city and locality",
                          content: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DropdownButtonFormField<String>(
                                value: city,
                                decoration: InputDecoration(
                                  labelText: 'Preferred City',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.smallBorderRadius,
                                    ),
                                  ),
                                ),
                                items: _cities
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  context.read<ProfileBloc>().add(
                                        UpdateProfileBuilderPreferredCityEvent(
                                          preferredCity: value,
                                        ),
                                      );
                                },
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: locality,
                                decoration: InputDecoration(
                                  labelText: 'Preferred Locality',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.smallBorderRadius,
                                    ),
                                  ),
                                ),
                                items: localities
                                    .map(
                                      (l) => DropdownMenuItem(
                                        value: l,
                                        child: Text(l),
                                      ),
                                    )
                                    .toList(),
                                onChanged: city == null
                                    ? null
                                    : (value) {
                                        if (value == null) return;
                                        context.read<ProfileBloc>().add(
                                              UpdateProfileBuilderPreferredLocalityEvent(
                                                preferredLocality: value,
                                              ),
                                            );
                                      },
                              ),
                              const Spacer(),
                            ],
                          ),
                          actions: NextButton(
                            onPressed: canContinue
                                ? () {
                                    context.push(AppRoutes.profileBuilderComplete);
                                  }
                                : null,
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
