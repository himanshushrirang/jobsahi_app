import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/utils/login_identifier.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/widgets/common/keyboard_dismiss_wrapper.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../../../shared/services/app_preferences.dart';
import '../../../core/extensions/localization_extension.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import 'approval_pending_dialog.dart';

class LoginOtpEmailScreen extends StatefulWidget {
  final bool showBackButton;
  final String? returnPath; // Path to redirect to after successful login
  final String? initialRole; // Selected tab role: student, recruiter, institute
  final String? initialEmail; // Pre-filled email from registration

  const LoginOtpEmailScreen({
    super.key,
    this.showBackButton = false, // Default false since login is auth root
    this.returnPath, // Optional return path after login
    this.initialRole,
    this.initialEmail,
  });

  @override
  State<LoginOtpEmailScreen> createState() => _LoginOtpEmailScreenState();
}

class _LoginOtpEmailScreenState extends State<LoginOtpEmailScreen> {
  late String _selectedRole;
  bool isOTPSelected = false; // false = Email selected, true = Phone selected (Phone hidden, default to Email)
  bool _isPasswordVisible = false;
  bool _isSubmitting = false; // Track submission state locally

  /// 👁 for password toggle

  // Add controllers for text fields
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Form keys for validation
  final _otpFormKey = GlobalKey<FormState>();
  final _emailFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _mobileController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LoginOtpEmailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialRole != null && widget.initialRole != oldWidget.initialRole) {
      setState(() {
        _selectedRole = widget.initialRole!;
      });
    }
    if (widget.initialEmail != null && widget.initialEmail != oldWidget.initialEmail) {
      _emailController.text = widget.initialEmail!;
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole ?? AppConstants.studentRole;
    if (widget.initialEmail != null && widget.initialEmail!.isNotEmpty) {
      _emailController.text = widget.initialEmail!;
    }
    // Reset submitting state when screen is initialized/resumed
    // This handles the case when user comes back from OTP screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final currentState = context.read<AuthBloc>().state;
        if (currentState is! AuthLoading && _isSubmitting) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        debugPrint("🔵 LoginScreen received state: ${state.runtimeType}");

        if (state is AuthLoading) {
          // Set submitting state when loading starts
          setState(() {
            _isSubmitting = true;
          });
        } else if (state is AuthError) {
          debugPrint("🔵 LoginScreen showing error: ${state.message}");
          // Reset submitting state on error
          setState(() {
            _isSubmitting = false;
          });
          if (_selectedRole != AppConstants.studentRole &&
              (isApprovalPendingMessage(state.message) ||
                  isApprovalRejectedMessage(state.message))) {
            showApprovalPendingDialog(
              context,
              role: _selectedRole,
              serverMessage: state.message,
            );
          } else {
            TopSnackBar.showError(
              context,
              message: state.message,
              duration: const Duration(seconds: 3),
            );
          }
        } else if (state is OtpSentState) {
          debugPrint("🔵 LoginScreen navigating to OTP code screen");
          // Reset submitting state before navigation
          setState(() {
            _isSubmitting = false;
          });
          TopSnackBar.showSuccess(
            context,
            message: context.l10n.otpSentSuccess,
            duration: const Duration(seconds: 2),
          );
          // Navigate to set password code screen (reused for phone login)
          context.push(
            AppRoutes.setPasswordCode,
            extra: {
              'purpose': 'phone_login',
              'phoneNumber': state.phoneNumber,
              'userId': state.userId,
            },
          );
        } else if (state is AuthSuccess) {
          debugPrint("🔵 LoginScreen showing success and navigating to popup");
          debugPrint("🔵 AuthSuccess message: ${state.message}");
          debugPrint("🔵 AuthSuccess user: ${state.user}");
          setState(() {
            _isSubmitting = false;
          });

          final mustReset = await AppPreferences.instance.mustResetPassword();
          if (mustReset && context.mounted) {
            context.go('${AppRoutes.changePassword}?required=true');
            return;
          }

          final role = (await AppPreferences.instance.getUserRole())?.toLowerCase().trim();
          if (role == AppConstants.recruiterRole) {
            if (context.mounted) {
              context.go(AppRoutes.recruiterHome);
            }
            return;
          } else if (role == AppConstants.instituteRole) {
            if (context.mounted) {
              context.go(AppRoutes.instituteHome);
            }
            return;
          }

          final returnPath = widget.returnPath;
          if (returnPath != null && returnPath.isNotEmpty) {
            context.go(
              '${AppRoutes.loginVerifiedPopup}?returnPath=${Uri.encodeComponent(returnPath)}',
            );
          } else {
            context.go(AppRoutes.loginVerifiedPopup);
          }
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          // Reset submitting state if not in loading and submitting is true
          // This handles the case when user comes back from OTP screen
          if (_isSubmitting && state is! AuthLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _isSubmitting = false;
                });
              }
            });
          }

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              _handleBackPress();
            },
            child: KeyboardDismissWrapper(
              child: Scaffold(
                backgroundColor: Colors.white,
                body: SafeArea(
                  child: Column(
                    children: [
                      // Sticky header section
                      Builder(
                        builder: (context) {
                          // Check if back button should be shown
                          final shouldShowBackButton =
                              widget.showBackButton && context.canPop();

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.largePadding,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// Back button (conditionally shown)
                                  if (shouldShowBackButton) ...[
                                    const SizedBox(height: 2),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.arrow_back,
                                        color: AppConstants.textPrimaryColor,
                                      ),
                                      onPressed: () {
                                        context.pop();
                                      },
                                    ),
                                    const SizedBox(height: 4),
                                  ] else
                                    const SizedBox(height: 16),

                                  /// Profile avatar & title
                                  Center(
                                    child: Column(
                                      children: [
                                        AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 250),
                                          transitionBuilder: (child, anim) => FadeTransition(
                                            opacity: anim,
                                            child: ScaleTransition(scale: anim, child: child),
                                          ),
                                          child: CircleAvatar(
                                            key: ValueKey(_selectedRole),
                                            radius: 36,
                                            backgroundColor: const Color(0xFFE0E7EF),
                                            child: Icon(
                                              _selectedRole == AppConstants.recruiterRole
                                                  ? Icons.business
                                                  : _selectedRole == AppConstants.instituteRole
                                                      ? Icons.account_balance
                                                      : Icons.person,
                                              size: 40,
                                              color: AppConstants.textPrimaryColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 200),
                                          child: Text(
                                            _selectedRole == AppConstants.recruiterRole
                                                ? 'Recruiter Sign In'
                                                : _selectedRole == AppConstants.instituteRole
                                                    ? 'Institute Sign In'
                                                    : context.l10n.signInWith,
                                            key: ValueKey('title_$_selectedRole'),
                                            style: const TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color: AppConstants.textPrimaryColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 200),
                                          child: Text(
                                            _selectedRole == AppConstants.recruiterRole
                                                ? 'Login to your Employer Portal'
                                                : _selectedRole == AppConstants.instituteRole
                                                    ? 'Login to your Institute Placement Cell'
                                                    : 'Login to your Student Account',
                                            key: ValueKey('sub_$_selectedRole'),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF4F789B),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        // 3 Role Tabs with sliding animation
                                        _buildRoleSelector(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                              ],
                            ),
                          );
                        },
                      ),

                      // Scrollable content section
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.largePadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),

                              /// Login input section - Email only (Phone hidden)
                              _buildEmailLogin(),

                              const SizedBox(height: 24),

                              /// Or divider & Social login buttons (for students only) with smooth animation
                              AnimatedSize(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOutCubic,
                                child: _selectedRole == AppConstants.studentRole && (kIsWeb || !Platform.isIOS)
                                    ? Column(
                                        children: [
                                          Row(
                                            children: [
                                              const Expanded(
                                                child: Divider(color: Color(0xFF58B248)),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                ),
                                                child: Text(
                                                  context.l10n.orLoginWith,
                                                  style: const TextStyle(
                                                    color: Color(0xFF58B248),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              const Expanded(
                                                child: Divider(color: Color(0xFF58B248)),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 20),

                                          /// Social login buttons
                                          _buildSocialLoginButtons(),
                                          const SizedBox(height: 24),
                                        ],
                                      )
                                    : const SizedBox.shrink(),
                              ),

                              /// Create account link
                              _buildCreateAccountLink(),
                              const SizedBox(height: 20),
                            ],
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
      ),
    );
  }

  /// Handle back press - show exit confirmation dialog
  void _handleBackPress() {
    _showExitConfirmation(context);
  }

  /// Show exit confirmation dialog
  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon and Title
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppConstants.errorColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.exit_to_app_rounded,
                          color: AppConstants.errorColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.exitApp,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textPrimaryColor,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.exitConfirm,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppConstants.textSecondaryColor,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Action buttons
                Container(height: 1, color: Colors.grey.shade200),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                        ),
                        child: Text(
                          context.l10n.cancel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.textSecondaryColor,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 50,
                      color: Colors.grey.shade200,
                    ),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(16),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            SystemNavigator.pop();
                          },
                          borderRadius: const BorderRadius.only(
                            bottomRight: Radius.circular(16),
                          ),
                          splashColor: AppConstants.errorColor.withValues(
                            alpha: 0.2,
                          ),
                          highlightColor: AppConstants.errorColor.withValues(
                            alpha: 0.1,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            alignment: Alignment.center,
                            child: Text(
                              context.l10n.exit,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.errorColor,
                              ),
                            ),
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
  }

  /// Email / Phone toggle button
  Widget _buildToggleButton(String text, bool active, VoidCallback onPressed) {
    final isPhone = text == "Phone";
    return Container(
      decoration: BoxDecoration(
        color: active ? AppConstants.textPrimaryColor : Colors.white,
        borderRadius: isPhone
            ? const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              )
            : const BorderRadius.only(
                topRight: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
        border: Border(
          top: BorderSide(color: AppConstants.textPrimaryColor, width: 1.5),
          bottom: BorderSide(color: AppConstants.textPrimaryColor, width: 1.5),
          left: isPhone
              ? BorderSide(color: AppConstants.textPrimaryColor, width: 1.5)
              : BorderSide.none,
          right: isPhone
              ? BorderSide.none
              : BorderSide(color: AppConstants.textPrimaryColor, width: 1.5),
        ),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: isPhone
                ? const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  )
                : const BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : AppConstants.textPrimaryColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// OTP login form
  Widget _buildOTPLogin() {
    return Form(
      key: _otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: context.l10n.mobileNumberLabel,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textPrimaryColor,
              ),
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _mobileController,
            decoration: InputDecoration(
              hintText: context.l10n.mobileNumberHint,
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFFE7EDF4),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '+91',
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              LengthLimitingTextInputFormatter(10),
              FilteringTextInputFormatter.digitsOnly,
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return context.l10n.enterMobileNumberErr;
              }
              if (value.length != 10) {
                return context.l10n.mobileNumber10DigitsErr;
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          /// Send OTP
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                      // Dismiss keyboard instantly
                      FocusScope.of(context).unfocus();
                      if (_otpFormKey.currentState!.validate()) {
                        context.read<AuthBloc>().add(
                          LoginWithOtpEvent(
                            phoneNumber: _mobileController.text,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5C9A24),
                disabledBackgroundColor: const Color(0xFF5C9A24),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadius,
                  ),
                ),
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
                      context.l10n.sendOtpBtn,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Alignment _getIndicatorAlignment(String role) {
    switch (role) {
      case AppConstants.recruiterRole:
        return Alignment.center;
      case AppConstants.instituteRole:
        return Alignment.centerRight;
      case AppConstants.studentRole:
      default:
        return Alignment.centerLeft;
    }
  }

  /// Builds role selector tabs with smooth sliding animation
  Widget _buildRoleSelector() {
    final roles = [
      {
        'role': AppConstants.studentRole,
        'label': 'Student',
        'icon': Icons.school_outlined,
        'activeIcon': Icons.school,
      },
      {
        'role': AppConstants.recruiterRole,
        'label': 'Recruiter',
        'icon': Icons.business_outlined,
        'activeIcon': Icons.business,
      },
      {
        'role': AppConstants.instituteRole,
        'label': 'Institute',
        'icon': Icons.account_balance_outlined,
        'activeIcon': Icons.account_balance,
      },
    ];

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Stack(
        children: [
          // Sliding background indicator pill
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOutCubic,
            alignment: _getIndicatorAlignment(_selectedRole),
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF5C9A24),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5C9A24).withOpacity(0.32),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tab labels & icons in foreground
          Row(
            children: roles.map((item) {
              final isSelected = _selectedRole == item['role'];
              final role = item['role'] as String;
              final label = item['label'] as String;
              final icon = isSelected
                  ? (item['activeIcon'] as IconData)
                  : (item['icon'] as IconData);

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_selectedRole != role) {
                      HapticFeedback.lightImpact();
                      setState(() {
                        _selectedRole = role;
                      });
                    }
                  },
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            icon,
                            key: ValueKey('${role}_$isSelected'),
                            size: 16,
                            color: isSelected ? Colors.white : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 5),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                          ),
                          child: Text(label),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Email login form
  Widget _buildEmailLogin() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Email or Student ID field
          Align(
            alignment: Alignment.centerLeft,
            child: RichText(
              text: TextSpan(
                text: _selectedRole == AppConstants.recruiterRole
                    ? 'Official / Work Email'
                    : _selectedRole == AppConstants.instituteRole
                        ? 'Official Institute Email'
                        : 'Email or Student ID',
                style: const TextStyle(fontSize: 14, color: Color(0xFF144B75)),
                children: const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: _selectedRole == AppConstants.recruiterRole
                  ? 'e.g. hr@company.com'
                  : _selectedRole == AppConstants.instituteRole
                      ? 'e.g. placement@institute.edu'
                      : 'Email or Student ID (e.g. 24CS260001)',
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
            ),
            keyboardType: _selectedRole == AppConstants.studentRole
                ? TextInputType.text
                : TextInputType.emailAddress,
            textCapitalization: _selectedRole == AppConstants.studentRole
                ? TextCapitalization.characters
                : TextCapitalization.none,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return _selectedRole == AppConstants.recruiterRole
                    ? 'Please enter your work email'
                    : _selectedRole == AppConstants.instituteRole
                        ? 'Please enter your institute email'
                        : context.l10n.enterEmailAddressErr;
              }
              if (_selectedRole == AppConstants.studentRole) {
                if (!LoginIdentifier.isValid(value)) {
                  return 'Enter a valid email or Student ID (e.g. 24CS260001)';
                }
              } else {
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                  return 'Please enter a valid email address';
                }
              }
              return null;
            },
          ),

          const SizedBox(height: 8),

          // Password field
          Align(
            alignment: Alignment.centerLeft,
            child: RichText(
              text: TextSpan(
                text: context.l10n.password,
                style: const TextStyle(fontSize: 14, color: Color(0xFF144B75)),
                children: const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              hintText: context.l10n.password,
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: const Color(0xFF0B537D),
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return context.l10n.enterPasswordErr;
              }
              if (value.length < 6) {
                return context.l10n.password6CharsErr;
              }
              return null;
            },
          ),

          const SizedBox(height: 4),

          // Forgot Password
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () {
                context.go(AppRoutes.forgotPassword);
              },
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  context.l10n.forgotPassword,
                  style: const TextStyle(color: Color(0xFF144B75)),
                ),
              ),
            ),
          ),

          const SizedBox(height: AppConstants.defaultPadding),

          // Sign In Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                      // Dismiss keyboard instantly
                      FocusScope.of(context).unfocus();
                      if (_emailFormKey.currentState!.validate()) {
                        final loginId = _emailController.text.trim();
                        final normalizedLoginId =
                            LoginIdentifier.isStudentId(loginId)
                            ? loginId.replaceAll(RegExp(r'\s+'), '').toUpperCase()
                            : loginId;
                        context.read<AuthBloc>().add(
                          LoginWithEmailEvent(
                            email: normalizedLoginId,
                            password: _passwordController.text.trim(),
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.secondaryColor,
                disabledBackgroundColor: AppConstants.secondaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadius,
                  ),
                ),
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
                      _selectedRole == AppConstants.recruiterRole
                          ? 'Sign In as Recruiter'
                          : _selectedRole == AppConstants.instituteRole
                              ? 'Sign In as Institute'
                              : context.l10n.signIn,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Google & LinkedIn login
  Widget _buildSocialLoginButtons() {
    return Column(
      children: [
        SignInButton(
          logoPath: AppConstants.googleLogoAsset,
          text: context.l10n.continueWithGoogle,
          onPressed: _isSubmitting
              ? () {} // Empty function when submitting
              : () {
                  debugPrint("🔵 Google login button pressed");
                  context.read<AuthBloc>().add(
                    const SocialLoginEvent(
                      provider: 'google',
                      context: null, // Google doesn't need context
                    ),
                  );
                },
        ),
        const SizedBox(height: 16),
        SignInButton(
          logoPath: AppConstants.linkedinLogoAsset,
          text: context.l10n.continueWithLinkedIn,
          onPressed: _isSubmitting
              ? () {} // Empty function when submitting
              : () {
                  debugPrint("🔵 LinkedIn login button pressed");
                  context.read<AuthBloc>().add(
                    SocialLoginEvent(
                      provider: 'linkedin',
                      context: context, // LinkedIn needs context for WebView
                    ),
                  );
                },
        ),
        if (!kIsWeb && Platform.isIOS) ...[
          const SizedBox(height: 16),
          SignInWithAppleButton(
            style: SignInWithAppleButtonStyle.black,
            height: 50,
            borderRadius: BorderRadius.circular(12),
            onPressed: _isSubmitting
                ? () {}
                : () {
                    debugPrint("🔵 Apple login button pressed");
                    context.read<AuthBloc>().add(
                      const SocialLoginEvent(
                        provider: 'apple',
                        context: null,
                      ),
                    );
                  },
          ),
        ],
      ],
    );
  }

  /// Create account link
  Widget _buildCreateAccountLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(context.l10n.notAMember + " "),
        InkWell(
          onTap: () {
            context.go('${AppRoutes.createAccount}?role=$_selectedRole');
          },
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              context.l10n.createAnAccount,
              style: const TextStyle(
                color: Color(0xFF58B248),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom social login button
class SignInButton extends StatelessWidget {
  final String logoPath;
  final String text;
  final VoidCallback onPressed;

  const SignInButton({
    super.key,
    required this.logoPath,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: Image.asset(
        logoPath,
        height: 24,
        width: 24,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
      ),
      label: Text(text),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
        minimumSize: const Size(double.infinity, 50),
        side: const BorderSide(color: Color(0xFFE0E7EF)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }
}
