import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/widgets/common/keyboard_dismiss_wrapper.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import 'approval_pending_dialog.dart';
import '../../../core/extensions/localization_extension.dart';

class CreateAccountScreen extends StatelessWidget {
  final String? initialRole;
  const CreateAccountScreen({super.key, this.initialRole});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(),
      child: _CreateAccountScreenView(initialRole: initialRole),
    );
  }
}

class _CreateAccountScreenView extends StatefulWidget {
  final String? initialRole;
  const _CreateAccountScreenView({this.initialRole});

  @override
  State<_CreateAccountScreenView> createState() =>
      _CreateAccountScreenViewState();
}

class _CreateAccountScreenViewState extends State<_CreateAccountScreenView> {
  /// Form key for validation
  final _formKey = GlobalKey<FormState>();

  /// Local state for submission tracking
  bool _isLocallySubmitting = false;

  /// Selected role: student, recruiter, institute
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole ?? AppConstants.studentRole;
  }

  /// Text editing controllers
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        // Track loading state
        if (state is AuthLoading) {
          setState(() {
            _isLocallySubmitting = true;
          });
        }

        // Reset loading state when returning to initial state (e.g., cancelled OAuth)
        if (state is AuthInitial && _isLocallySubmitting) {
          setState(() {
            _isLocallySubmitting = false;
          });
        }

        // Handle specific error states with snackbars
        if (state is EmailAlreadyExistsError) {
          setState(() {
            _isLocallySubmitting = false;
          });
          _showErrorSnackBar(
            context,
            context.l10n.emailAlreadyExists,
          );
          // Clear email field
          _emailController.clear();
        } else if (state is PhoneAlreadyExistsError) {
          setState(() {
            _isLocallySubmitting = false;
          });
          _showErrorSnackBar(
            context,
            context.l10n.phoneAlreadyExists,
          );
          // Clear phone field
          _phoneController.clear();
        } else if (state is AuthError) {
          // Check if this is a success message being treated as error
          if (state.message.toLowerCase().contains('registered successfully') ||
              state.message.toLowerCase().contains('account created') ||
              state.message.toLowerCase().contains('student profile')) {
            if (_selectedRole == AppConstants.recruiterRole ||
                _selectedRole == AppConstants.instituteRole) {
              final router = GoRouter.of(context);
              await showApprovalPendingDialog(
                context,
                role: _selectedRole,
                justRegistered: true,
              );
              router.go('?role=&email=');
            } else {
              TopSnackBar.showSuccess(context, message: 'Account registered! Please sign in.');
              context.go('?role=&email=');
            }
          } else {
            setState(() {
              _isLocallySubmitting = false;
            });
            _showErrorSnackBar(context, state.message);
          }
        } else if (state is AccountCreationSuccess) {
          if (_selectedRole == AppConstants.recruiterRole ||
              _selectedRole == AppConstants.instituteRole) {
            final router = GoRouter.of(context);
            await showApprovalPendingDialog(
              context,
              role: _selectedRole,
              justRegistered: true,
            );
            router.go('?role=&email=');
          } else {
            TopSnackBar.showSuccess(context, message: 'Account registered successfully! Please sign in.');
            context.go('?role=&email=');
          }
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          bool isPasswordVisible = false;
          bool isConfirmPasswordVisible = false;
          bool isTermsAccepted = false;

          if (state is CreateAccountFormState) {
            isPasswordVisible = state.isPasswordVisible;
            isConfirmPasswordVisible = state.isConfirmPasswordVisible;
            isTermsAccepted = state.isTermsAccepted;
          }

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              // Check if can pop, otherwise go to login
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('?role=');
              }
            },
            child: KeyboardDismissWrapper(
              child: Scaffold(
                backgroundColor: Colors.white,
                body: SafeArea(
                  child: Column(
                    children: [
                      // Sticky header (always visible)
                      Transform.translate(
                        offset: const Offset(0, -2),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.largePadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// Back button
                              IconButton(
                                icon: const Icon(
                                  Icons.arrow_back,
                                  color: AppConstants.textPrimaryColor,
                                ),
                                onPressed: () {
                                  // Check if can pop, otherwise go to login
                                  if (context.canPop()) {
                                    context.pop();
                                  } else {
                                    context.go('?role=');
                                  }
                                },
                              ),
                              const SizedBox(height: 4),

                              /// Profile avatar & title
                              Center(
                                child: Column(
                                  children: [
                                    CircleAvatar(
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
                                    const SizedBox(height: 6),
                                    Text(
                                      _selectedRole == AppConstants.recruiterRole
                                          ? 'Create Recruiter Account'
                                          : _selectedRole == AppConstants.instituteRole
                                              ? 'Create Institute Account'
                                              : context.l10n.createAccountTitle,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppConstants.textPrimaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _selectedRole == AppConstants.recruiterRole
                                          ? 'Post jobs, find verified candidates & hire top talent'
                                          : _selectedRole == AppConstants.instituteRole
                                              ? 'Manage student placements and organize campus drives'
                                              : context.l10n.createAccountSubtitle,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF4F789B),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 14),
                                    // Role selector tabs
                                    _buildRoleSelector(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),

                      // Scrollable form content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.largePadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20),

                              /// Form fields
                              Form(
                                key: _formKey,
                                child: _buildFormFields(
                                  context,
                                  isPasswordVisible,
                                  isConfirmPasswordVisible,
                                  isTermsAccepted,
                                ),
                              ),
                              const SizedBox(height: 24),

                              if (kIsWeb || !Platform.isIOS) ...[
                                /// Or divider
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
                                        context.l10n.orSignUpWith,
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

                                /// Social buttons
                                _buildSocialLoginButtons(),
                                const SizedBox(height: 24),
                              ],

                              /// Sign in link
                              _buildSignInLink(),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),

                      // Fixed bottom button
                      Container(
                        padding: const EdgeInsets.all(
                          AppConstants.largePadding,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            top: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        child: _buildSubmitButton(
                          context,
                          _isLocallySubmitting,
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

  Alignment _getIndicatorAlignment(String role) {
    switch (role) {
      case AppConstants.studentRole:
        return Alignment.centerLeft;
      case AppConstants.recruiterRole:
        return Alignment.center;
      case AppConstants.instituteRole:
        return Alignment.centerRight;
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
                            key: ValueKey('_'),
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

  /// Builds the form fields with modern styling
  Widget _buildFormFields(
    BuildContext context,
    bool isPasswordVisible,
    bool isConfirmPasswordVisible,
    bool isTermsAccepted,
  ) {
    return Column(
      children: [
        // Full Name / Company Name / Institute Name
        _buildFormField(
          controller: _fullNameController,
          label: _selectedRole == AppConstants.recruiterRole
              ? 'Company / Recruiter Name'
              : _selectedRole == AppConstants.instituteRole
                  ? 'Institute Name'
                  : context.l10n.fullNameLabel,
          hint: _selectedRole == AppConstants.recruiterRole
              ? 'e.g. Acme Technologies'
              : _selectedRole == AppConstants.instituteRole
                  ? 'e.g. National Institute of Tech'
                  : context.l10n.fullNameHint,
          prefixIcon: _selectedRole == AppConstants.recruiterRole
              ? Icons.business
              : _selectedRole == AppConstants.instituteRole
                  ? Icons.account_balance
                  : Icons.person,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return _selectedRole == AppConstants.recruiterRole
                  ? 'Please enter company or recruiter name'
                  : _selectedRole == AppConstants.instituteRole
                      ? 'Please enter institute name'
                      : context.l10n.fullNameRequired;
            }
            final trimmedValue = value.trim();
            if (_selectedRole == AppConstants.studentRole) {
              final nameParts = trimmedValue.split(RegExp(r'\s+'));
              if (nameParts.length < 2) {
                return context.l10n.fullNameTwoWords;
              }
              for (String part in nameParts) {
                if (part.length < 3) {
                  return context.l10n.fullNameLetters;
                }
              }
            } else {
              if (trimmedValue.length < 2) {
                return 'Name must be at least 2 characters';
              }
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Email
        _buildFormField(
          controller: _emailController,
          label: _selectedRole == AppConstants.recruiterRole
              ? 'Official / Work Email'
              : _selectedRole == AppConstants.instituteRole
                  ? 'Official Institute Email'
                  : context.l10n.emailLabel,
          hint: _selectedRole == AppConstants.recruiterRole
              ? 'e.g. hr@company.com'
              : _selectedRole == AppConstants.instituteRole
                  ? 'e.g. placement@institute.edu'
                  : context.l10n.emailHint,
          prefixIcon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.emailRequired;
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return context.l10n.invalidEmail;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Phone Number
        _buildFormField(
          controller: _phoneController,
          label: _selectedRole == AppConstants.recruiterRole
              ? 'Work Contact Number'
              : _selectedRole == AppConstants.instituteRole
                  ? 'Institute Contact Number'
                  : context.l10n.phoneLabel,
          hint: context.l10n.phoneHint,
          prefixIcon: Icons.phone,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.phoneRequired;
            }
            if (value.length != 10) {
              return context.l10n.phoneDigits;
            }
            if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
              return context.l10n.phoneNumbersOnly;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Password
        _buildFormField(
          controller: _passwordController,
          label: context.l10n.passwordLabel,
          hint: context.l10n.passwordHint,
          prefixIcon: Icons.lock,
          isPassword: true,
          passwordVisible: isPasswordVisible,
          onPasswordToggle: () {
            context.read<AuthBloc>().add(
              TogglePasswordVisibilityEvent(
                isPassword: true,
                isVisible: !isPasswordVisible,
              ),
            );
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.enterPasswordErr;
            }
            if (value.length < 6) {
              return context.l10n.passwordTooShort;
            }
            // Enforce complexity: uppercase, lowercase, digit, special char
            final hasUppercase = RegExp(r'[A-Z]').hasMatch(value);
            final hasLowercase = RegExp(r'[a-z]').hasMatch(value);
            final hasDigit = RegExp(r'[0-9]').hasMatch(value);
            final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(value);
            if (!hasUppercase || !hasLowercase || !hasDigit || !hasSpecial) {
              return context.l10n.passwordComplexity;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Confirm Password
        _buildFormField(
          controller: _confirmPasswordController,
          label: context.l10n.confirmPasswordLabel,
          hint: context.l10n.confirmPasswordHint,
          prefixIcon: Icons.lock,
          isPassword: true,
          passwordVisible: isConfirmPasswordVisible,
          onPasswordToggle: () {
            context.read<AuthBloc>().add(
              TogglePasswordVisibilityEvent(
                isPassword: false,
                isVisible: !isConfirmPasswordVisible,
              ),
            );
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.enterPasswordErr;
            }
            if (value != _passwordController.text) {
              return context.l10n.passwordsDoNotMatch;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // Terms and Conditions Checkbox
        Row(
          children: [
            Checkbox(
              value: isTermsAccepted,
              onChanged: (value) {
                context.read<AuthBloc>().add(
                  ToggleTermsAcceptanceEvent(isAccepted: value ?? false),
                );
              },
              activeColor: const Color(0xFF144B75),
            ),
            GestureDetector(
              onTap: () {
                context.read<AuthBloc>().add(
                  ToggleTermsAcceptanceEvent(isAccepted: !isTermsAccepted),
                );
              },
              child: Text(
                context.l10n.acceptTerms,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF144B75),
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Helper method for form fields with modern styling
  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    bool isPassword = false,
    bool? passwordVisible,
    VoidCallback? onPasswordToggle,
    List<TextInputFormatter>? inputFormatters,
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
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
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
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      passwordVisible ?? false
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey[600],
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
  Widget _buildSubmitButton(BuildContext context, bool isSubmitting) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : () => _submitForm(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF5C9A24),
          disabledBackgroundColor: const Color(0xFF5C9A24),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isSubmitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                context.l10n.signUpBtn,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  /// Social Login Buttons with modern styling
  Widget _buildSocialLoginButtons() {
    return Column(
      children: [
        SignInButton(
          logoPath: AppConstants.googleLogoAsset,
          text: context.l10n.continueWithGoogle,
          onPressed: _isLocallySubmitting
              ? () {} // Empty function when submitting
              : () {
                  debugPrint("🔵 Google signup button pressed");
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
          onPressed: _isLocallySubmitting
              ? () {} // Empty function when submitting
              : () {
                  debugPrint("🔵 LinkedIn signup button pressed");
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
            onPressed: _isLocallySubmitting
                ? () {}
                : () {
                    debugPrint("🔵 Apple signup button pressed");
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

  /// Builds the sign in link with modern styling
  Widget _buildSignInLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(context.l10n.alreadyHaveAccount),
        InkWell(
          onTap: () {
            context.go('${AppRoutes.loginOtpEmail}?role=$_selectedRole');
          },
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              context.l10n.signInLink,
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

  /// Submits the form
  void _submitForm(BuildContext context) {
    // Dismiss keyboard instantly
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      // Get current state to check terms acceptance
      final currentState = context.read<AuthBloc>().state;
      bool isTermsAccepted = false;

      if (currentState is CreateAccountFormState) {
        isTermsAccepted = currentState.isTermsAccepted;
      }

      // Check if terms are accepted
      if (!isTermsAccepted) {
        TopSnackBar.showError(
          context,
          message: context.l10n.pleaseAcceptTerms,
        );
        return;
      }

      // Create account with selected role
      context.read<AuthBloc>().add(
        CreateAccountEvent(
          name: _fullNameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          role: _selectedRole,
        ),
      );
    }
  }

  /// Shows error snackbar
  void _showErrorSnackBar(BuildContext context, String message) {
    TopSnackBar.showError(context, message: message);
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
