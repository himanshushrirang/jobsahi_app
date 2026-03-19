import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../services/cv_generator_service.dart';
import '../../../shared/services/file_upload_service.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';

class DownloadResumeBottomSheet extends StatefulWidget {
  final Map<String, dynamic> userProfile;
  final List<String> skills;
  final List<Map<String, dynamic>> education;
  final List<Map<String, dynamic>> experience;
  final List<Map<String, dynamic>> socialLinks;
  final String? profileImagePath;

  const DownloadResumeBottomSheet({
    super.key,
    required this.userProfile,
    required this.skills,
    required this.education,
    required this.experience,
    required this.socialLinks,
    this.profileImagePath,
  });

  @override
  State<DownloadResumeBottomSheet> createState() => _DownloadResumeBottomSheetState();
}

class _DownloadResumeBottomSheetState extends State<DownloadResumeBottomSheet> {
  String? _loadingType; // null, 'custom', 'all', 'sync'
  final ResumeGeneratorService _cvService = ResumeGeneratorService.instance;

  final Map<String, bool> _selectedSections = {
    'showImage': true,
    'showGeneralInfo': true,
    'showBio': true,
    'showEducation': true,
    'showExperience': true,
    'showSkills': true,
    'showLanguages': true,
    'showSocialLinks': true,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 16), // Increased spacing from top
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Padding(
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
                    Icons.auto_awesome_rounded,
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
                        'Resume Builder',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textPrimaryColor,
                        ),
                      ),
                      Text(
                        'Select fields to include in your PDF',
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
          const SizedBox(height: 15),
          const Divider(),

          // Field Selection List
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _buildThemeToggle('Profile Image', 'showImage', Icons.image_outlined),
                _buildThemeToggle('General Info', 'showGeneralInfo', Icons.person_outline_rounded),
                _buildThemeToggle('About Me / Bio', 'showBio', Icons.badge_outlined),
                _buildThemeToggle('Education', 'showEducation', Icons.school_outlined),
                _buildThemeToggle('Work Experience', 'showExperience', Icons.work_outline_rounded),
                _buildThemeToggle('Skills', 'showSkills', Icons.psychology_outlined),
                _buildThemeToggle('Languages', 'showLanguages', Icons.language_rounded),
                _buildThemeToggle('Social Links', 'showSocialLinks', Icons.link_rounded),
              ],
            ),
          ),

          const Divider(),
          const SizedBox(height: 10),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Custom Download Button
                _buildActionButton(
                  onPressed: _loadingType != null ? null : () => _generatePDF(config: _selectedSections, type: 'custom'),
                  label: _loadingType == 'custom' ? 'Generating...' : 'Download Custom Resume',
                  isPrimary: true,
                  isLoading: _loadingType == 'custom',
                  icon: Icons.file_download_rounded,
                ),
                
                const SizedBox(height: 12),
                
                // All Info Button
                _buildActionButton(
                  onPressed: _loadingType != null ? null : () => _generatePDF(config: null, type: 'all'),
                  label: _loadingType == 'all' ? 'Generating...' : 'Download Resume with All Info',
                  isPrimary: false,
                  isLoading: _loadingType == 'all',
                  icon: Icons.file_download_rounded,
                ),

                const SizedBox(height: 12),

                // Sync Button
                _buildActionButton(
                  onPressed: _loadingType != null ? null : () => _syncToProfile(),
                  label: _loadingType == 'sync' ? 'Syncing...' : 'Sync Resume with Profile',
                  isPrimary: false,
                  isLoading: _loadingType == 'sync',
                  icon: Icons.cloud_upload_rounded,
                  description: 'Direclty upload your generated resume to your Jobsahi profile for faster job applications.',
                ),
                
                const SizedBox(height: 10),
              ],
            ),
          ),
          
          SizedBox(height: MediaQuery.of(context).padding.bottom + 15),
        ],
      ),
    );
  }

  Widget _buildThemeToggle(String title, String key, IconData icon) {
    return CheckboxListTile(
      value: _selectedSections[key],
      onChanged: (val) {
        setState(() {
          _selectedSections[key] = val ?? false;
        });
      },
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      secondary: Icon(icon, color: AppConstants.primaryColor, size: 22),
      activeColor: AppConstants.secondaryColor,
      checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
    );
  }

  Widget _buildActionButton({
    required VoidCallback? onPressed,
    required String label,
    required bool isPrimary,
    required IconData icon,
    bool isLoading = false,
    String? description,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: isPrimary ? AppConstants.secondaryColor : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: isPrimary ? null : Border.all(color: AppConstants.secondaryColor, width: 1.5),
            boxShadow: isPrimary ? [
              BoxShadow(
                color: AppConstants.secondaryColor.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ] : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading)
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isPrimary ? Colors.white : AppConstants.secondaryColor,
                        ),
                      ),
                    )
                  else
                    Icon(
                      icon,
                      color: isPrimary ? Colors.white : AppConstants.secondaryColor,
                      size: 20,
                    ),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isPrimary ? Colors.white : AppConstants.secondaryColor,
                    ),
                  ),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11,
                    color: isPrimary 
                      ? Colors.white.withOpacity(0.9) 
                      : AppConstants.textSecondaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generatePDF({Map<String, bool>? config, required String type}) async {
    setState(() => _loadingType = type);
    try {
      final file = await _cvService.generatePDF(
        userProfile: widget.userProfile,
        skills: widget.skills,
        education: widget.education,
        experience: widget.experience,
        socialLinks: widget.socialLinks,
        profileImagePath: widget.profileImagePath,
        config: config,
      );

      if (file != null) {
        if (mounted) {
          TopSnackBar.showSuccess(context, message: 'Resume generated successfully!');
          await _cvService.shareFile(file);
        }
      } else {
        throw Exception('Failed to generate Resume');
      }
    } catch (e) {
      if (mounted) {
        TopSnackBar.showError(context, message: 'Error generating Resume: $e');
      }
    } finally {
      if (mounted) setState(() => _loadingType = null);
    }
  }

  Future<void> _syncToProfile() async {
    setState(() => _loadingType = 'sync');
    try {
      final file = await _cvService.generatePDF(
        userProfile: widget.userProfile,
        skills: widget.skills,
        education: widget.education,
        experience: widget.experience,
        socialLinks: widget.socialLinks,
        profileImagePath: widget.profileImagePath,
        config: null, // Full Resume for sync
      );

      if (file == null) {
        throw Exception('Failed to generate Resume PDF');
      }

      final fileUploadService = FileUploadService();
      final bytes = await file.readAsBytes();
      
      final platformFile = PlatformFile(
        path: file.path,
        name: file.path.split(Platform.pathSeparator).last,
        size: await file.length(),
        bytes: bytes,
      );

      final result = await fileUploadService.uploadResume(platformFile);
      
      if (result['success'] == true) {
        if (mounted) {
          context.read<ProfileBloc>().add(RefreshProfileDataEvent());
          TopSnackBar.showSuccess(context, message: 'Resume synced successfully to your Jobsahi profile!');
        }
      } else {
        throw Exception(result['message'] ?? 'Sync failed');
      }
    } catch (e) {
      if (mounted) {
        TopSnackBar.showError(context, message: 'Sync failed: $e');
      }
    } finally {
      if (mounted) setState(() => _loadingType = null);
    }
  }
}

void showDownloadResumeBottomSheet({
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
    builder: (context) => DownloadResumeBottomSheet(
      userProfile: userProfile,
      skills: skills,
      education: education,
      experience: experience,
      socialLinks: socialLinks,
      profileImagePath: profileImagePath,
    ),
  );
}
