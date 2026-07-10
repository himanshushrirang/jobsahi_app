import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_constants.dart';
import '../../core/di/injection_container.dart';
import '../../shared/services/api_service.dart';
import '../../shared/services/app_preferences.dart';
import '../../features/profile/bloc/profile_bloc.dart';
import '../../features/profile/bloc/profile_event.dart';
import '../../features/profile/bloc/profile_state.dart';
import '../../shared/widgets/common/top_snackbar.dart';
import '../../shared/utils/api_error_helper.dart';

/// Application Utilities
/// Contains common utility functions used across the application
class ApplicationUtils {
  static bool _dashboardPhonePromptShown = false;
  static const List<String> _phoneKeys = [
    'phone',
    'phone_number',
    'mobile',
    'mobile_number',
    'contactPhone',
    'contact_phone',
  ];

  /// Validate phone number (10 digits, not all zeros)
  static bool _isValidPhone(String? val) {
    if (val == null || val.isEmpty) return false;
    final digits = val.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 10) return false;
    // Reject if all zeros
    if (digits == '0000000000') return false;
    return true;
  }

  /// Public helper to check if phone is valid for UI purposes
  static bool isValidPhoneForUi(String? val) => _isValidPhone(val);

  /// Dashboard/login entry phone check:
  /// - Tries to fetch profile from API (force refresh)
  /// - If phone is missing, shows a friendly popup asking to add phone number
  /// - If profile can't be verified (API error/timeout), we **do not block** the user
  /// - Session guard ensures popup shows only once per session
  static Future<void> promptPhoneOnDashboardEntry({
    required BuildContext context,
  }) async {
    if (_dashboardPhonePromptShown) return;

    // Ensure we are logged in
    final appPrefs = sl<AppPreferences>();
    final isLoggedIn = await appPrefs.isLoggedIn();
    if (!isLoggedIn) return;

    final localPhone = await appPrefs.getUserPhone();
    if (_isValidPhone(localPhone)) {
      debugPrint(
        '🔵 [ApplicationUtils] Dashboard entry: valid phone found locally.',
      );
      return;
    }

    // Check internet connection first
    final hasInternet = await _checkInternetConnection();
    if (!hasInternet) {
      debugPrint(
        '⚠️ [ApplicationUtils] Dashboard entry: no internet connection. Showing offline snackbar.',
      );
      if (context.mounted) {
        TopSnackBar.showOffline(
          context,
          onRefresh: () => promptPhoneOnDashboardEntry(context: context),
        );
      }
      return;
    }

    final profileBloc = context.read<ProfileBloc>();

    debugPrint(
      '🔵 [ApplicationUtils] Dashboard entry: checking phone (via API)...',
    );
    final resolvedState = await _loadProfileFromApi(profileBloc);
    if (resolvedState is! ProfileDetailsLoaded) {
      debugPrint(
        '⚠️ [ApplicationUtils] Dashboard entry: unable to verify phone right now. State: ${resolvedState.runtimeType}',
      );
      return;
    }

    final phone = getPhoneFromProfile(resolvedState.userProfile);
    debugPrint('🔵 [ApplicationUtils] Dashboard entry API phone: "$phone"');

    if (phone == null || phone.isEmpty) {
      // Try to get raw phone even if invalid for pre-filling
      final rawPhone = _getRawPhoneFromProfile(resolvedState.userProfile);
      _dashboardPhonePromptShown = true;
      await _showPhoneRequiredDialog(
        context,
        title: 'Phone Number',
        message:
            'अपना मोबाइल नंबर अपडेट करें, ताकि सभी ज़रूरी सूचनाएँ और अपडेट समय पर आप तक पहुँच सकें।',
        actionButtonText: 'Save',
        initialPhone: rawPhone,
      );
    }
  }

  /// Extracts any phone number from the profile map regardless of validity
  static String? _getRawPhoneFromProfile(Map<String, dynamic> profile) {
    for (final key in _phoneKeys) {
      final val = profile[key]?.toString().trim();
      if (val != null && val.isNotEmpty) return val;
    }
    final personalInfo = profile['personal_info'];
    if (personalInfo is Map<String, dynamic>) {
      for (final key in _phoneKeys) {
        final val = personalInfo[key]?.toString().trim();
        if (val != null && val.isNotEmpty) return val;
      }
    }
    final contactInfo = profile['contact_info'];
    if (contactInfo is Map<String, dynamic>) {
      for (final key in _phoneKeys) {
        final val = contactInfo[key]?.toString().trim();
        if (val != null && val.isNotEmpty) return val;
      }
    }
    return null;
  }

  /// Checks if the device has an active internet connection
  static Future<bool> _checkInternetConnection() async {
    if (kIsWeb) {
      // dart:io InternetAddress is not supported on Web.
      // For now, assume web has internet since it's running in browser.
      return true;
    }
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Forces a profile refresh and waits for the next loaded/error state.
  /// This ensures the phone number check is based on API response.
  static Future<ProfileState> _loadProfileFromApi(
    ProfileBloc profileBloc,
  ) async {
    final waitForResult = profileBloc.stream.firstWhere(
      (state) => state is ProfileDetailsLoaded || state is ProfileError,
    );

    profileBloc.add(const LoadProfileDataEvent(forceRefresh: true));

    try {
      return await waitForResult.timeout(const Duration(seconds: 12));
    } on TimeoutException {
      return const ProfileError(
        message: 'Request timed out while loading profile. Please retry.',
      );
    }
  }

  /// Extracts phone number from various possible keys in the profile map
  static String? getPhoneFromProfile(Map<String, dynamic> profile) {
    // 1. Check top-level keys
    for (final key in _phoneKeys) {
      final val = profile[key]?.toString().trim();
      if (_isValidPhone(val)) return val;
    }

    // 2. Check personal_info sub-map if exists
    final personalInfo = profile['personal_info'];
    if (personalInfo is Map<String, dynamic>) {
      for (final key in _phoneKeys) {
        final val = personalInfo[key]?.toString().trim();
        if (_isValidPhone(val)) return val;
      }
    }

    // 3. Check contact_info sub-map, where student_profiles.contact_phone lands.
    final contactInfo = profile['contact_info'];
    if (contactInfo is Map<String, dynamic>) {
      for (final key in _phoneKeys) {
        final val = contactInfo[key]?.toString().trim();
        if (_isValidPhone(val)) return val;
      }
    }

    return null;
  }

  static Future<void> showPhoneRequiredDialog(
    BuildContext context, {
    String? title,
    String? message,
    String? actionButtonText,
    String? initialPhone,
  }) {
    return _showPhoneRequiredDialog(
      context,
      title: title,
      message: message,
      actionButtonText: actionButtonText,
      initialPhone: initialPhone,
    );
  }

  static Future<void> _showPhoneRequiredDialog(
    BuildContext context, {
    String? title,
    String? message,
    String? actionButtonText,
    String? initialPhone,
  }) async {
    final phoneController = TextEditingController(text: initialPhone);
    String? fieldError;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (context, setState) {
            Future<void> onSave() async {
              final raw = phoneController.text.trim();
              final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');

              if (!_isValidPhone(digits)) {
                setState(() {
                  fieldError = 'Please enter a valid phone number';
                });
                return;
              }

              setState(() {
                fieldError = null;
                isSaving = true;
              });

              try {
                final apiService = sl<ApiService>();
                // Changed back to put as the PHP backend strictly requires PUT
                final response = await apiService.put(
                  AppConstants.updatePhoneNumberEndpoint,
                  data: {'phone_number': digits},
                );

                debugPrint(
                  '🔵 [ApplicationUtils] Phone update response: ${response.statusCode} - ${response.data}',
                );

                // Handle cases where API returns 200 but with an error status in body
                final responseData = response.data;
                if (responseData is Map<String, dynamic>) {
                  final status = responseData['status'];
                  final success = responseData['success'];
                  // Some APIs use 'status', some use 'success'
                  if ((status != null && status == false) ||
                      (success != null && success == false)) {
                    setState(() {
                      fieldError =
                          responseData['message'] ??
                          responseData['msg'] ??
                          'Unable to save phone number';
                      isSaving = false;
                    });
                    return;
                  }
                }

                final profileBloc = context.read<ProfileBloc>();
                profileBloc.add(const LoadProfileDataEvent(forceRefresh: true));

                if (Navigator.of(dialogContext).canPop()) {
                  Navigator.of(dialogContext).pop();
                }
              } catch (e) {
                debugPrint(
                  '🔴 [ApplicationUtils] Error saving phone number: $e',
                );
                setState(() {
                  final raw = e.toString();
                  final extracted = raw.contains('Exception:')
                      ? raw.split('Exception:').last.trim()
                      : raw;
                  final errorMsg = sanitizeApiUserMessage(extracted);
                  fieldError = errorMsg.isNotEmpty
                      ? errorMsg
                      : 'Unable to save phone number. Please try again.';
                  isSaving = false;
                });
              }
            }

            return Dialog(
              elevation: 12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.largePadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppConstants.secondaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.phone_android_rounded,
                        color: AppConstants.secondaryColor,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title ?? 'Phone Number',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textPrimaryColor,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message ??
                          'अपना मोबाइल नंबर अपडेट करें, ताकि सभी ज़रूरी सूचनाएँ और अपडेट समय पर आप तक पहुँच सकें।',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppConstants.textSecondaryColor.withOpacity(0.9),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: phoneController,
                      enabled: !isSaving,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => onSave(),
                      decoration: InputDecoration(
                        labelText: 'Phone number',
                        errorText: fieldError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.smallBorderRadius,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : onSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.secondaryColor,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.smallBorderRadius,
                            ),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                actionButtonText ?? 'Save',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Show a success dialog with a custom title and message
  static void showSuccessDialog(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onConfirm,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppConstants.successColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppConstants.successColor,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Message
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondaryColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // OK Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      onConfirm?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.successColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadius,
                        ),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show an error dialog with a custom title and message
  static void showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onConfirm,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Error Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppConstants.errorColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline,
                    color: AppConstants.errorColor,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Message
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondaryColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // OK Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      onConfirm?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.errorColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadius,
                        ),
                      ),
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show a confirmation dialog
  static Future<bool> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.help_outline,
                    color: Colors.orange,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Message
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondaryColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop(false);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppConstants.textSecondaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.borderRadius,
                            ),
                          ),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          cancelText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop(true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.successColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.borderRadius,
                            ),
                          ),
                        ),
                        child: Text(
                          confirmText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  /// Encodes a numeric ID for URL sharing (obfuscation using base64Url)
  static String encodeDriveId(String id) {
    try {
      final bytes = utf8.encode('cd_$id');
      return base64Url.encode(bytes).replaceAll('=', '');
    } catch (e) {
      return id;
    }
  }

  /// Decodes an obfuscated drive ID back to its numeric value
  static String decodeDriveId(String encodedId) {
    try {
      if (int.tryParse(encodedId) != null) return encodedId;

      String normalized = encodedId;
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }
      final decoded = utf8.decode(base64Url.decode(normalized));
      if (decoded.startsWith('cd_')) {
        return decoded.substring(3);
      }
      return encodedId;
    } catch (e) {
      return encodedId;
    }
  }
}
