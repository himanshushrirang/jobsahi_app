import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../core/utils/app_constants.dart';
import '../../../features/settings/bloc/settings_bloc.dart';
import '../../../features/settings/bloc/settings_event.dart';
import '../../../features/settings/bloc/settings_state.dart';

class LanguageSelectionModal extends StatelessWidget {
  final VoidCallback? onLanguageSelected;

  const LanguageSelectionModal({
    super.key,
    this.onLanguageSelected,
  });

  static Future<void> show(BuildContext context, {VoidCallback? onLanguageSelected}) {
    return showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => LanguageSelectionModal(onLanguageSelected: onLanguageSelected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SettingsBloc>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.selectLanguage,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.choosePreferredLanguage,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              Locale? currentLocale;
              if (state is SettingsLoaded) {
                currentLocale = state.locale;
              } else if (state is LanguageUpdatedState) {
                currentLocale = state.locale;
              }

              return Column(
                children: [
                  _LanguageOption(
                    title: context.l10n.english,
                    subtitle: context.l10n.defaultLabel,
                    isSelected: currentLocale?.languageCode == 'en',
                    onTap: () {
                      bloc.add(const UpdateLanguageEvent(locale: Locale('en', 'US')));
                      _handleSelection(context);
                    },
                  ),
                  const SizedBox(height: 12),
                  _LanguageOption(
                    title: 'हिन्दी',
                    subtitle: context.l10n.hindiLabel,
                    isSelected: currentLocale?.languageCode == 'hi',
                    onTap: () {
                      bloc.add(const UpdateLanguageEvent(locale: Locale('hi', 'IN')));
                      _handleSelection(context);
                    },
                  ),
                  const SizedBox(height: 12),
                  _LanguageOption(
                    title: context.l10n.systemDefault,
                    subtitle: context.l10n.autoDetect,
                    isSelected: currentLocale == null,
                    onTap: () {
                      bloc.add(const UpdateLanguageEvent(locale: null));
                      _handleSelection(context);
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _handleSelection(BuildContext context) {
    if (onLanguageSelected != null) {
      onLanguageSelected!();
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
          color: isSelected ? AppConstants.primaryColor.withValues(alpha: 0.05) : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppConstants.primaryColor : Colors.grey.shade300,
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
                      color: isSelected ? AppConstants.primaryColor : AppConstants.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? AppConstants.primaryColor.withValues(alpha: 0.7) : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppConstants.primaryColor,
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
