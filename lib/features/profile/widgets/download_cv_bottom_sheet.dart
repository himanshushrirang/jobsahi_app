import 'package:flutter/material.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../services/cv_generator_service.dart';

class DownloadCVBottomSheet extends StatefulWidget {
  final Map<String, dynamic> userProfile;
  final List<String> skills;
  final List<Map<String, dynamic>> education;
  final List<Map<String, dynamic>> experience;
  final List<Map<String, dynamic>> socialLinks;
  final String? profileImagePath;

  const DownloadCVBottomSheet({
    super.key,
    required this.userProfile,
    required this.skills,
    required this.education,
    required this.experience,
    required this.socialLinks,
    this.profileImagePath,
  });

  @override
  State<DownloadCVBottomSheet> createState() => _DownloadCVBottomSheetState();
}

class _DownloadCVBottomSheetState extends State<DownloadCVBottomSheet> {
  bool _isGenerating = false;
  final CVGeneratorService _cvService = CVGeneratorService.instance;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_rounded,
                    color: AppConstants.primaryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Download Your CV',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textPrimaryColor,
                        ),
                      ),
                      Text(
                        'Professional PDF format',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppConstants.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Download PDF Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isGenerating ? null : _generatePDF,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.red.shade400,
                        Colors.red.shade600,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isGenerating)
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      else
                        const Icon(
                          Icons.picture_as_pdf_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      const SizedBox(width: 12),
                      Text(
                        _isGenerating ? 'Generating CV...' : 'Download as PDF',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Info Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppConstants.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppConstants.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your professional CV with clickable social links will be generated',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppConstants.primaryColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
        ],
      ),
    );
  }

  Future<void> _generatePDF() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final file = await _cvService.generatePDF(
        userProfile: widget.userProfile,
        skills: widget.skills,
        education: widget.education,
        experience: widget.experience,
        socialLinks: widget.socialLinks,
        profileImagePath: widget.profileImagePath,
      );

      if (!mounted) return;

      if (file != null) {
        Navigator.of(context).pop();

        TopSnackBar.showSuccess(
          context,
          message: 'CV generated successfully!',
        );

        await Future.delayed(const Duration(milliseconds: 300));
        await _cvService.shareFile(file);
      } else {
        TopSnackBar.showError(
          context,
          message: 'Failed to generate CV. Please try again.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      TopSnackBar.showError(
        context,
        message: 'Error: ${e.toString()}',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }
}

void showDownloadCVBottomSheet({
  required BuildContext context,
  required Map<String, dynamic> userProfile,
  required List<String> skills,
  required List<Map<String, dynamic>> education,
  required List<Map<String, dynamic>> experience,
  required List<Map<String, dynamic>> socialLinks,
  String? profileImagePath,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DownloadCVBottomSheet(
      userProfile: userProfile,
      skills: skills,
      education: education,
      experience: experience,
      socialLinks: socialLinks,
      profileImagePath: profileImagePath,
    ),
  );
}
