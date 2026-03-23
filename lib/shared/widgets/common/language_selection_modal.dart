import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../core/utils/app_constants.dart';
import '../../../features/settings/bloc/settings_bloc.dart';
import '../../../features/settings/bloc/settings_event.dart';
import '../../../features/settings/bloc/settings_state.dart';

class LanguageSelectionModal extends StatefulWidget {
  final VoidCallback? onLanguageSelected;

  const LanguageSelectionModal({
    super.key,
    this.onLanguageSelected,
  });

  static Future<void> show(BuildContext context, {VoidCallback? onLanguageSelected}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: LanguageSelectionModal(onLanguageSelected: onLanguageSelected),
      ),
    );
  }

  @override
  State<LanguageSelectionModal> createState() => _LanguageSelectionModalState();
}

class _LanguageSelectionModalState extends State<LanguageSelectionModal> {
  Locale? _selectedLocale;
  bool _initializedSelection = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedSelection) return;
    final state = context.read<SettingsBloc>().state;
    if (state is SettingsLoaded) {
      _selectedLocale = state.locale;
    } else if (state is LanguageUpdatedState) {
      _selectedLocale = state.locale;
    }
    _initializedSelection = true;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 520),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.language_rounded,
                    color: AppConstants.primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.selectLanguage,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.textPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.choosePreferredLanguage,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Divider(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 18),
            Column(
              children: [
                _LanguageOption(
                  title: context.l10n.english,
                  subtitle: context.l10n.defaultLabel,
                  isSelected: _selectedLocale?.languageCode == 'en',
                  onTap: () {
                    setState(() {
                      _selectedLocale = const Locale('en', 'US');
                    });
                  },
                ),
                const SizedBox(height: 12),
                _LanguageOption(
                  title: 'हिन्दी',
                  subtitle: context.l10n.hindiLabel,
                  isSelected: _selectedLocale?.languageCode == 'hi',
                  onTap: () {
                    setState(() {
                      _selectedLocale = const Locale('hi', 'IN');
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedLocale == null ? null : () => _handleContinue(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.successColor,
                  disabledBackgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.grey.shade600,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  context.l10n.continueToApp,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleContinue(BuildContext context) {
    if (_selectedLocale == null) return;
    context.read<SettingsBloc>().add(UpdateLanguageEvent(locale: _selectedLocale));
    _handleSelection(context);
  }

  void _handleSelection(BuildContext context) {
    if (widget.onLanguageSelected != null) {
      widget.onLanguageSelected!();
    }
    Navigator.pop(context);
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.successColor.withValues(alpha: 0.08) : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppConstants.successColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppConstants.successColor : AppConstants.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? AppConstants.successColor.withValues(alpha: 0.8) : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppConstants.successColor,
                size: 24,
              )
            else
              Icon(
                Icons.circle_outlined,
                color: Colors.grey.shade400,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
