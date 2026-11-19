import 'package:flutter/material.dart';
import '../../../core/utils/app_constants.dart';

bool isApprovalPendingMessage(String message) {
  final m = message.toLowerCase();
  return m.contains('not verified') ||
      m.contains('pending admin approval') ||
      m.contains('under admin review') ||
      m.contains('under verification');
}

bool isApprovalRejectedMessage(String message) {
  final m = message.toLowerCase();
  return m.contains('was rejected') || m.contains('is suspended');
}

Future<void> showApprovalPendingDialog(
  BuildContext context, {
  required String role,
  bool justRegistered = false,
  String? serverMessage,
}) {
  final isInstitute = role == AppConstants.instituteRole;
  final rejected = serverMessage != null && isApprovalRejectedMessage(serverMessage);

  final String title;
  final String body;
  if (rejected) {
    title = isInstitute ? 'Institute account blocked' : 'Account blocked';
    body = '$serverMessage';
  } else if (justRegistered) {
    title = 'Registration submitted';
    body = isInstitute
        ? 'Your institute registration is under review. Our team will verify your details and activate your dashboard after approval. You can sign in once it is approved.'
        : 'Your recruiter account is under verification. Approval can take up to 24 hours. You can sign in and start hiring once it is approved.';
  } else {
    title = 'Approval pending';
    body = isInstitute
        ? 'Your institute account is still under review. You will get dashboard access after admin approval.'
        : 'Your recruiter account is still under verification. Approval can take up to 24 hours. Please try again after you get the approval.';
  }

  final color = rejected ? AppConstants.errorColor : AppConstants.primaryColor;

  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  rejected ? Icons.block_rounded : Icons.hourglass_top_rounded,
                  color: color,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.45,
                  color: AppConstants.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('OK', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
