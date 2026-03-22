import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/extensions/localization_extension.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_state.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc(),
      child: _TermsConditionsPageView(),
    );
  }
}

class _TermsConditionsPageView extends StatelessWidget {
  const _TermsConditionsPageView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        return PopScope(
          canPop: true,
          onPopInvoked: (didPop) {
            if (didPop) {
              return;
            }
            // Handle system back button
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.settings);
            }
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Column(
                children: [
                  // Header section with icon, title, description and back button
                  Container(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Back button
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppConstants.textPrimaryColor,
                          ),
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.settings);
                            }
                          },
                        ),
                        const SizedBox(height: 4),

                        // Icon and title
                        Center(
                          child: Column(
                            children: [
                              const CircleAvatar(
                                radius: 40,
                                backgroundColor: Color(0xFFE0E7EF),
                                child: Icon(
                                  Icons.article_outlined,
                                  size: 45,
                                  color: AppConstants.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                context.l10n.termsConditions,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppConstants.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Satpuda Group's Jobsahi.com",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF4F789B),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // Main content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.largePadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.acceptanceOfTerms,
                              content: context.l10n.acceptanceOfTermsContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.descriptionOfServices,
                              content: context.l10n.descriptionOfServicesContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.userAccounts,
                              content: context.l10n.userAccountsContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.locationInfo,
                              content: context.l10n.locationPermissionContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.userContent,
                              content: context.l10n.userContentContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.jobApplications,
                              content: context.l10n.jobApplicationsContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.privacyPolicy,
                              content: context.l10n.privacyTermsContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.dataDeletion,
                              content: context.l10n.dataDeletionTermsContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.limitationOfLiability,
                              content: context.l10n.limitationOfLiabilityContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.termination,
                              content: context.l10n.terminationContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.governingLaw,
                              content: context.l10n.governingLawContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.changesToTerms,
                              content: context.l10n.changesToTermsContent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildCardSection(
                            child: _buildSection(
                              title: context.l10n.contact,
                              content: context.l10n.contactContent,
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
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

  Widget _buildSection({required String title, required String content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          content,
          style: AppConstants.bodyStyle.copyWith(
            color: const Color(0xFF4F789B),
            height: 1.6,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCardSection({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
