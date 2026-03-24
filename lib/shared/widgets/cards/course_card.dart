/// Course Card Widget
/// Displays course information in a card format

library;

import 'package:flutter/material.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/extensions/localization_extension.dart';

class CourseCard extends StatelessWidget {
  static const Color backgroundColor = Color(0xFFF5F9FC);

  final Map<String, dynamic> course;
  final VoidCallback onTap;
  final VoidCallback? onSaveToggle;

  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.onSaveToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white, // Pure white background
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: AppConstants.smallPadding),
            _buildCourseInfo(),
            const SizedBox(height: AppConstants.smallPadding),
            _buildRatingAndDuration(context),
            const SizedBox(height: AppConstants.smallPadding),
            _buildActionButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // Course logo/icon
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppConstants.successColor,
            borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
          ),
          child: const Icon(Icons.school, color: Colors.white, size: 24),
        ),
        const SizedBox(width: AppConstants.defaultPadding),
        // Course title and category
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course['title'] ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${context.l10n.categoryLabel}: ${course['category'] ?? ''}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppConstants.textSecondaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCourseInfo() {
    return Text(
      course['description'] ?? '',
      style: const TextStyle(
        fontSize: 14,
        color: AppConstants.textSecondaryColor,
        height: 1.4,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildRatingAndDuration(BuildContext context) {
    return Row(
      children: [
        // Duration
        Text(
          '${context.l10n.durationLabel}: ${course['duration'] ?? ''}',
          style: const TextStyle(
            fontSize: 14,
            color: AppConstants.textPrimaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return Row(
      children: [
        // Course View button
        Expanded(
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.successColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppConstants.smallBorderRadius,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Text(
              context.l10n.courseView,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        // Save button on the right side
        if (onSaveToggle != null) ...[
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onSaveToggle,
              customBorder: const CircleBorder(),
              splashColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade200,
              radius: 20,
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      course['isSaved'] == true
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: course['isSaved'] == true
                          ? AppConstants.primaryColor
                          : Colors.grey.shade700,
                      size: 18,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      course['isSaved'] == true
                          ? context.l10n.saved
                          : context.l10n.save,
                      style: TextStyle(
                        fontSize: 9,
                        color: course['isSaved'] == true
                            ? AppConstants.primaryColor
                            : Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact Course Card for horizontal lists
class CompactCourseCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final VoidCallback onTap;
  final VoidCallback? onSaveToggle;

  const CompactCourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.onSaveToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white, // Pure white background
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Container(
        width: 288.8,
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppConstants.successColor,
                    borderRadius: BorderRadius.circular(
                      AppConstants.smallBorderRadius,
                    ),
                  ),
                  child: const Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppConstants.smallPadding),
                Expanded(
                  child: Text(
                    course['title'] ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textPrimaryColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              '${context.l10n.categoryLabel}: ${course['category'] ?? ''}',
              style: const TextStyle(
                fontSize: 12,
                color: AppConstants.textSecondaryColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${context.l10n.durationLabel}: ${course['duration'] ?? ''}',
              style: const TextStyle(
                fontSize: 12,
                color: AppConstants.textPrimaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.successColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.smallBorderRadius,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      context.l10n.courseView,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                // Save button on the right side
                if (onSaveToggle != null) ...[
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onSaveToggle,
                      customBorder: const CircleBorder(),
                      splashColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade200,
                      radius: 20,
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              course['isSaved'] == true
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: course['isSaved'] == true
                                  ? AppConstants.primaryColor
                                  : Colors.grey.shade700,
                              size: 18,
                            ),
                            const SizedBox(height: 1),
                            Text(
                              course['isSaved'] == true
                                  ? context.l10n.saved
                                  : context.l10n.save,
                              style: TextStyle(
                                fontSize: 9,
                                color: course['isSaved'] == true
                                    ? AppConstants.primaryColor
                                    : Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
