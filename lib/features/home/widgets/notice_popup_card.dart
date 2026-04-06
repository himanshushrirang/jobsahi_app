import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/utils/app_constants.dart';
import '../models/notice_popup.dart';

class NoticePopupCard extends StatelessWidget {
  final NoticePopup notice;
  final VoidCallback onClose;
  final VoidCallback? onOpenLink;

  const NoticePopupCard({
    super.key,
    required this.notice,
    required this.onClose,
    this.onOpenLink,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: 8,
        ),
        constraints: const BoxConstraints(minHeight: 250),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: AppConstants.primaryColor.withOpacity(0.22),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 24,
              spreadRadius: 1.5,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: AppConstants.primaryColor.withOpacity(0.08),
              blurRadius: 14,
              spreadRadius: 0.5,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (notice.hasImage)
                CachedNetworkImage(
                  imageUrl: notice.image!,
                  width: double.infinity,
                  height: 170,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => const SizedBox.shrink(),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 10, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notice.title.isNotEmpty ? notice.title : 'Notice',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.textPrimaryColor,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onClose,
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close, size: 20, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
              if (notice.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Text(
                    notice.description,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppConstants.textSecondaryColor,
                      height: 1.4,
                    ),
                  ),
                ),
              if (notice.hasLink && onOpenLink != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      onPressed: onOpenLink,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppConstants.secondaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.smallBorderRadius,
                          ),
                        ),
                      ),
                      child: const Text('View'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
