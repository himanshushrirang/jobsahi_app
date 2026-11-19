import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/extensions/localization_extension.dart';
import '../bloc/settings_bloc.dart' hide DeleteAccountEvent;
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../../../shared/widgets/loaders/jobsahi_loader.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';

/// Settings Page
///
/// ⚠️ IMPORTANT: This page does NOT use location services.
/// No location permission checks or location service initialization happens here.
/// If you see location-related dialogs when opening this page, it's likely from:
/// - Android system automatically prompting for location accuracy
/// - Some other part of the app checking location in background
///
/// This page only handles:
/// - Password change
/// - Notification permissions
/// - Notification preferences
/// - Privacy policy
/// - Terms & conditions
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        // Handle system back button
        if (context.canPop()) {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // Header section with back icon, title, and notification icon
              Container(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Row(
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
                        }
                      },
                    ),

                    Expanded(
                      child: Text(
                        context.l10n.settings,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textPrimaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Notification icon removed
                  ],
                ),
              ),

              // Settings list
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    _buildSettingItem(
                      context,
                      icon: Icons.language,
                      title: context.l10n.language,
                      onTap: () => _showLanguageSelector(context),
                    ),
                    _buildSettingItem(
                      context,
                      icon: Icons.lock_outline,
                      title: context.l10n.passwordChange,
                      onTap: () {
                        context.push(AppRoutes.changePassword);
                      },
                    ),
                    _buildSettingItem(
                      context,
                      icon: Icons.notifications_outlined,
                      title: context.l10n.notificationSettings,
                      onTap: () {
                        context.push(AppRoutes.notificationSettings);
                      },
                    ),
                    _buildSettingItem(
                      context,
                      icon: Icons.privacy_tip_outlined,
                      title: context.l10n.privacyPolicy,
                      onTap: () {
                        context.push(AppRoutes.privacyPolicy);
                      },
                    ),
                    _buildSettingItem(
                      context,
                      icon: Icons.article_outlined,
                      title: context.l10n.termsAndConditions,
                      onTap: () {
                        context.push(AppRoutes.termsConditions);
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildSettingItem(
                      context,
                      icon: Icons.delete_forever_outlined,
                      title: 'Delete Account',
                      isDestructive: true,
                      onTap: () => _showDeleteAccountDialog(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final borderRadius = BorderRadius.circular(AppConstants.borderRadius);
    final color = isDestructive ? AppConstants.errorColor : AppConstants.primaryColor;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: isDestructive
                ? AppConstants.errorColor.withValues(alpha: 0.3)
                : Colors.grey.shade300,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          mouseCursor: SystemMouseCursors.click,
          onTap: onTap,
          splashColor: isDestructive
              ? AppConstants.errorColor.withValues(alpha: 0.2)
              : null,
          highlightColor: isDestructive
              ? AppConstants.errorColor.withValues(alpha: 0.1)
              : null,
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            leading: Icon(icon, color: color, size: 24),
            title: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AccountDeletedSuccess) {
            Navigator.of(dialogContext).pop();
            context.go(AppRoutes.loginOtpEmail);
            TopSnackBar.showSuccess(
              context,
              message: 'Your account has been deleted successfully.',
            );
          } else if (state is AuthError) {
            Navigator.of(dialogContext).pop();
            TopSnackBar.showError(context, message: state.message);
          }
        },
        child: const _DeleteAccountDialog(),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    final bloc = context.read<SettingsBloc>();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return BlocBuilder<SettingsBloc, SettingsState>(
          bloc: bloc,
          builder: (context, state) {
            Locale? currentLocale;
            if (state is SettingsLoaded) {
              currentLocale = state.locale;
            } else if (state is LanguageUpdatedState) {
              currentLocale = state.locale;
            } else if (bloc.state is SettingsLoaded) {
              // Fallback to current bloc state if the current emitted state doesn't have locale
              // (like during SettingsLoading)
              currentLocale = (bloc.state as SettingsLoaded).locale;
            }

            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.language,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildLanguageOption(
                    context,
                    title: context.l10n.systemDefault,
                    isSelected: currentLocale == null,
                    onTap: () {
                      bloc.add(const UpdateLanguageEvent(locale: null));
                      Navigator.pop(context);
                    },
                  ),
                  _buildLanguageOption(
                    context,
                    title: context.l10n.english,
                    isSelected: currentLocale?.languageCode == 'en',
                    onTap: () {
                      bloc.add(const UpdateLanguageEvent(locale: Locale('en', 'US')));
                      Navigator.pop(context);
                    },
                  ),
                  _buildLanguageOption(
                    context,
                    title: 'हिन्दी (${context.l10n.hindi})',
                    isSelected: currentLocale?.languageCode == 'hi',
                    onTap: () {
                      bloc.add(const UpdateLanguageEvent(locale: Locale('hi', 'IN')));
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLanguageOption(
    BuildContext context, {
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppConstants.primaryColor : AppConstants.textPrimaryColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppConstants.primaryColor)
          : null,
      onTap: onTap,
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _isDeleting = false;

  void _handleDelete() {
    setState(() {
      _isDeleting = true;
    });
    context.read<AuthBloc>().add(const DeleteAccountEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                children: [
                  if (!_isDeleting) ...[
                    const Text(
                      'Delete Account',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.errorColor,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Are you sure you want to permanently delete your Jobsahi account? All your applications, profile, and data will be permanently removed. This action cannot be undone.',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    const JobsahiLoader(
                      size: 50,
                      strokeWidth: 4,
                      message: 'Deleting your account...',
                      showMessage: true,
                    ),
                  ],
                ],
              ),
            ),
            if (!_isDeleting) ...[
              Container(height: 1, color: Colors.grey.shade300),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                      ),
                      child: Text(
                        context.l10n.cancel,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppConstants.textSecondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 48, color: Colors.grey.shade300),
                  Expanded(
                    child: TextButton(
                      onPressed: _handleDelete,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppConstants.errorColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
