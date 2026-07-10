import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/utils/application_utils.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../../../core/extensions/localization_extension.dart';
import '../bloc/campus_drive_bloc.dart';
import '../bloc/campus_drive_event.dart';
import '../bloc/campus_drive_state.dart';
import '../models/campus_drive.dart';
import '../../../core/services/app_review_service.dart';
import '../../../shared/widgets/common/qr_share_dialog.dart';
import 'package:share_plus/share_plus.dart';

class CampusCompanyDetailsScreen extends StatefulWidget {
  final String driveId;
  final String companyId;

  const CampusCompanyDetailsScreen({
    super.key,
    required this.driveId,
    required this.companyId,
  });

  @override
  State<CampusCompanyDetailsScreen> createState() =>
      _CampusCompanyDetailsScreenState();
}

class _CampusCompanyDetailsScreenState extends State<CampusCompanyDetailsScreen> {
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final int driveIdInt = int.tryParse(widget.driveId) ??
        (int.tryParse(ApplicationUtils.decodeDriveId(widget.driveId)) ?? 0);
        
    if (driveIdInt > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<CampusDriveBloc>().add(LoadDriveDetailsEvent(driveIdInt));
        }
      });
    }
  }

  void _submitApplication(int driveId, int companyId) {
    setState(() {
      _isSubmitting = true;
    });

    final preferences = [{'company_id': companyId}];

    context.read<CampusDriveBloc>().add(
      ApplyToDriveEvent(driveId: driveId, preferences: preferences),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int targetDriveId = int.tryParse(widget.driveId) ??
        (int.tryParse(ApplicationUtils.decodeDriveId(widget.driveId)) ?? 0);
    final int targetCompanyId = int.tryParse(widget.companyId) ?? 0;

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          context.l10n.companyTab ?? 'Company Details',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textPrimaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocConsumer<CampusDriveBloc, CampusDriveState>(
        listener: (context, state) {
          if (state.status == CampusDriveStatus.failure &&
              state.errorMessage != null &&
              _isSubmitting) {
            TopSnackBar.showError(context, message: state.errorMessage!);
            setState(() {
              _isSubmitting = false;
            });
          } else if (state.applicationSubmitted && _isSubmitting) {
            setState(() {
              _isSubmitting = false;
            });

            ApplicationUtils.showSuccessDialog(
              context,
              title: context.l10n.appliedSuccessTitle,
              message: context.l10n.appliedSuccessMsg,
              onConfirm: () {
                AppReviewService.requestAppReview();
                context.read<CampusDriveBloc>().add(LoadDriveDetailsEvent(targetDriveId));
              },
            );
          }
        },
        builder: (context, state) {
          if (targetDriveId <= 0 || targetCompanyId <= 0) {
            return Center(
              child: Text(
                context.l10n.invalidDriveLink ?? 'Invalid Link',
                style: const TextStyle(fontSize: 16),
              ),
            );
          }

          if (state.isDetailsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppConstants.secondaryColor,
                ),
              ),
            );
          }

          if (state.status == CampusDriveStatus.failure && state.selectedDriveDetails == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage ?? context.l10n.failedLoadCampus,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CampusDriveBloc>().add(LoadDriveDetailsEvent(targetDriveId));
                    },
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            );
          }

          final details = state.selectedDriveDetails;
          if (details == null || details.drive.id != targetDriveId) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppConstants.secondaryColor,
                ),
              ),
            );
          }

          final drive = details.drive;
          final driveApplication = details.application;
          final companies = details.companies;
          final hasApplied = (driveApplication?.id ?? 0) > 0 || drive.hasApplied == true;

          // Find the specific company
          CampusDriveCompany? company;
          try {
            company = companies.firstWhere((c) => c.companyId == targetCompanyId);
          } catch (e) {
            return Center(
              child: Text(
                context.l10n.noResultsFound ?? 'Company not found',
                style: const TextStyle(fontSize: 16),
              ),
            );
          }

          // Check if already applied to this specific company
          bool appliedToThisCompany = false;
          if (driveApplication != null) {
            for (final pref in driveApplication.preferences) {
              if (pref.driveCompanyId == company.id) {
                appliedToThisCompany = true;
                break;
              }
            }
          }

          final isDriveLive = drive.status.toLowerCase() == 'live';

          return Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Company Header Card
                  Container(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (company.logo != null && company.logo!.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  company.logo!,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _buildPlaceholderLogo(),
                                ),
                              )
                            else
                              _buildPlaceholderLogo(),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    company.companyName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppConstants.textPrimaryColor,
                                    ),
                                  ),
                                  if (company.companyLocation != null &&
                                      company.companyLocation!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on, size: 14, color: AppConstants.textSecondaryColor),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            company.companyLocation!,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: AppConstants.textSecondaryColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.share, color: AppConstants.secondaryColor),
                                  onPressed: () {
                                    final encodedId = ApplicationUtils.encodeDriveId(drive.id.toString());
                                    final url = 'https://jobsahi.com/campus-drive/$encodedId/company/${company!.companyId}';
                                    Share.share(
                                      'Check out ${company.companyName} on Jobsahi!\n\n$url',
                                      subject: company.companyName,
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.qr_code_2, color: AppConstants.secondaryColor),
                                  onPressed: () {
                                    final encodedId = ApplicationUtils.encodeDriveId(drive.id.toString());
                                    final url = 'https://jobsahi.com/campus-drive/$encodedId/company/${company!.companyId}';
                                    QrShareDialog.show(
                                      context,
                                      url: url,
                                      title: company.companyName,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (company.jobRoles != null && company.jobRoles!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: company.jobRoles!.map((role) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppConstants.successColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  role,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppConstants.successColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Vacancies & Drive Info
                  Container(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(Icons.group, 'Vacancies', company.vacancies.toString()),
                        const Divider(height: 24),
                        _buildInfoRow(Icons.event, 'Campus Drive', drive.title),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.business, 'Organizer', drive.organizer),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Criteria section
                  if (company.criteria != null && company.criteria!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(AppConstants.defaultPadding),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Eligibility Criteria & Details',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...company.criteria!.entries.where((entry) {
                            final key = entry.key.toLowerCase();
                            return key != 'branches' &&
                                   !key.startsWith('manual_') &&
                                   !key.startsWith('_');
                          }).map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_circle_outline, size: 18, color: AppConstants.successColor),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppConstants.textPrimaryColor,
                                          height: 1.4,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: '${_formatKey(entry.key)}: ',
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          TextSpan(text: entry.value.toString()),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Description section
                  if (company.companyDescription != null && company.companyDescription!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(AppConstants.defaultPadding),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'About Company/Role',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            company.companyDescription!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppConstants.textSecondaryColor,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ],
              ),
            ),
            bottomNavigationBar: isDriveLive ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: ElevatedButton(
                  onPressed: appliedToThisCompany || hasApplied || _isSubmitting
                      ? null
                      : () => _submitApplication(targetDriveId, company!.id), // Send campus_drive_companies.id
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.successColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                    ),
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          appliedToThisCompany 
                              ? 'Already Applied' 
                              : hasApplied
                                  ? 'Applied to other companies'
                                  : 'Apply to this Company',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ) : null,
          );
        },
      ),
    );
  }

  Widget _buildPlaceholderLogo() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.business, size: 30, color: Colors.grey),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppConstants.textSecondaryColor),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppConstants.textSecondaryColor,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppConstants.textPrimaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  String _formatKey(String key) {
    if (key.toLowerCase() == 'min_cgpa') {
      return 'Description';
    }
    return key
        .split('_')
        .map((word) => word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
}
