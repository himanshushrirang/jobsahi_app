import 'package:flutter/material.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/common/keyboard_dismiss_wrapper.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/app_preferences.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/extensions/localization_extension.dart';

class ChangePasswordPage extends StatefulWidget {
  final bool requiredOnboarding;

  const ChangePasswordPage({super.key, this.requiredOnboarding = false});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isOldPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissWrapper(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.largePadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),

                      /// Back button
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppConstants.textPrimaryColor,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 4),

                      /// Profile avatar & title
                      Center(
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 40,
                              backgroundColor: Color(0xFFE0E7EF),
                              child: Icon(
                                Icons.lock_outline,
                                size: 45,
                                color: AppConstants.textPrimaryColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.l10n.changeYourPassword,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.textPrimaryColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.l10n.changePasswordDesc,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4F789B),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      /// Form fields
                      Form(key: _formKey, child: _buildFormFields()),
                      const SizedBox(height: 24),

                      /// Password requirements
                      _buildPasswordRequirements(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // Fixed bottom button
              Container(
                padding: const EdgeInsets.all(AppConstants.largePadding),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Column(
                  children: [
                    _buildSubmitButton(),
                    if (widget.requiredOnboarding) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _isLoading ? null : _handleNotNow,
                        child: Text(
                          'Not Now',
                          style: TextStyle(
                            color: AppConstants.textSecondaryColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the form fields with modern styling
  Widget _buildFormFields() {
    return Column(
      children: [
        // Current Password
        _buildFormField(context,
          controller: _oldPasswordController,
          label: context.l10n.currentPasswordLabel,
          hint: context.l10n.currentPasswordHint,
          prefixIcon: Icons.lock,
          isPassword: true,
          passwordVisible: _isOldPasswordVisible,
          onPasswordToggle: () {
            setState(() {
              _isOldPasswordVisible = !_isOldPasswordVisible;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.currentPasswordRequired;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // New Password
        _buildFormField(context,
          controller: _newPasswordController,
          label: context.l10n.newPasswordLabel,
          hint: context.l10n.newPasswordHint,
          prefixIcon: Icons.lock_outline,
          isPassword: true,
          passwordVisible: _isNewPasswordVisible,
          onPasswordToggle: () {
            setState(() {
              _isNewPasswordVisible = !_isNewPasswordVisible;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.newPasswordRequired;
            }
            if (value.length < 6) {
              return context.l10n.passwordTooShort;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Confirm Password
        _buildFormField(context,
          controller: _confirmPasswordController,
          label: context.l10n.confirmPasswordLabel,
          hint: context.l10n.confirmPasswordHint,
          prefixIcon: Icons.lock_outline,
          isPassword: true,
          passwordVisible: _isConfirmPasswordVisible,
          onPasswordToggle: () {
            setState(() {
              _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.pleaseConfirmPassword;
            }
            if (value != _newPasswordController.text) {
              return context.l10n.passwordsDoNotMatch;
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Helper method for form fields with modern styling
  Widget _buildFormField(BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    required String? Function(String?) validator,
    bool isPassword = false,
    bool? passwordVisible,
    VoidCallback? onPasswordToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label.replaceAll('*', ''),
            style: const TextStyle(fontSize: 14, color: Color(0xFF144B75)),
            children: [
              if (label.contains('*'))
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword ? !(passwordVisible ?? false) : false,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFFF1F5F9),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      passwordVisible ?? false
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: onPasswordToggle,
                  )
                : null,
          ),
          validator: validator,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  /// Builds the submit button with modern styling
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handlePasswordChange,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF5C9A24),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                context.l10n.changePasswordBtn,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  /// Builds password requirements section
  Widget _buildPasswordRequirements() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 20,
                color: AppConstants.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.passwordRequirementsTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildRequirementItem(
            context.l10n.pwdReq1,
            Icons.check_circle_outline,
            Colors.green,
          ),
          const SizedBox(height: 8),

          _buildRequirementItem(
            context.l10n.pwdReq2,
            Icons.check_circle_outline,
            Colors.green,
          ),
          const SizedBox(height: 8),

          _buildRequirementItem(
            context.l10n.pwdReq3,
            Icons.check_circle_outline,
            Colors.green,
          ),
          const SizedBox(height: 8),

          _buildRequirementItem(
            context.l10n.pwdReq4,
            Icons.check_circle_outline,
            Colors.green,
          ),
        ],
      ),
    );
  }

  /// Builds individual requirement item
  Widget _buildRequirementItem(String text, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: AppConstants.textSecondaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleNotNow() async {
    await AppPreferences.instance.setPasswordResetDeferred(true);
    if (!mounted) return;
    context.go(AppRoutes.profileBuilderStep1);
  }

  Future<void> _handlePasswordChange() async {
    // Dismiss keyboard instantly
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Client-side checks
    final currentPassword = _oldPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (newPassword != confirmPassword) {
      _showErrorDialog(context.l10n.passwordsDoNotMatch);
      return;
    }
    if (newPassword.length < 6) {
      _showErrorDialog(context.l10n.passwordTooShort);
      return;
    }
    if (newPassword == currentPassword) {
      _showErrorDialog(context.l10n.newPasswordMustBeDifferent);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Ensure token is set in ApiService
      final token = await AppPreferences.instance.getToken();
      if (token != null && token.isNotEmpty) {
        ApiService().setAuthToken(token);
      }

      final result = await ApiService().changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      final ok = result['status'] == true;
      final message = (result['message'] ?? '').toString();

      if (!mounted) return;

      if (ok) {
        await AppPreferences.instance.setMustResetPassword(false);
        await AppPreferences.instance.setPasswordResetDeferred(false);
        _showSuccessDialog();
      } else {
        _showErrorDialog(message.isNotEmpty
            ? message
            : context.l10n.failedToChangePassword);
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        _showErrorDialog(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: AppConstants.successColor,
              size: 24,
            ),
            const SizedBox(width: AppConstants.smallPadding),
            Text(context.l10n.successTitle),
          ],
        ),
        content: Text(context.l10n.passwordChangedSuccess),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
              if (widget.requiredOnboarding) {
                context.go(AppRoutes.profileBuilderStep1);
                return;
              }
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                context.go(AppRoutes.settings);
              }
            },
            child: Text(
              context.l10n.okBtn,
              style: const TextStyle(color: AppConstants.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: AppConstants.errorColor, size: 24),
            const SizedBox(width: AppConstants.smallPadding),
            Text(context.l10n.errorTitle),
          ],
        ),
        content: Text(context.l10n.failedToChangePasswordErr(error)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              context.l10n.okBtn,
              style: const TextStyle(color: AppConstants.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
