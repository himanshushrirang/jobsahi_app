import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../../../core/extensions/localization_extension.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/app_constants.dart';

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
      onPopInvoked: (didPop) {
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
  }) {
    final borderRadius = BorderRadius.circular(AppConstants.borderRadius);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: Colors.grey.shade300),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          mouseCursor: SystemMouseCursors.click,
          onTap: onTap,
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            leading: Icon(icon, color: AppConstants.primaryColor, size: 24),
            title: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: AppConstants.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppConstants.primaryColor,
            ),
          ),
        ),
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
