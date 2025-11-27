import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

enum NotificationType {
  success,
  error,
  warning,
  info,
}

class NotificationBanner extends StatelessWidget {
  final String message;
  final NotificationType type;
  final bool showIcon;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final Duration? autoDismissAfter;

  const NotificationBanner({
    super.key,
    required this.message,
    this.type = NotificationType.info,
    this.showIcon = true,
    this.showCloseButton = true,
    this.onClose,
    this.autoDismissAfter,
  });

  Color _getBackgroundColor() {
    switch (type) {
      case NotificationType.success:
        return AppColors.success.withOpacity(0.1);
      case NotificationType.error:
        return AppColors.error.withOpacity(0.1);
      case NotificationType.warning:
        return AppColors.warning.withOpacity(0.1);
      case NotificationType.info:
        return AppColors.info.withOpacity(0.1);
    }
  }

  Color _getBorderColor() {
    switch (type) {
      case NotificationType.success:
        return AppColors.success;
      case NotificationType.error:
        return AppColors.error;
      case NotificationType.warning:
        return AppColors.warning;
      case NotificationType.info:
        return AppColors.info;
    }
  }

  IconData _getIcon() {
    switch (type) {
      case NotificationType.success:
        return Icons.check_circle;
      case NotificationType.error:
        return Icons.error;
      case NotificationType.warning:
        return Icons.warning;
      case NotificationType.info:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        border: Border.all(
          color: _getBorderColor(),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (showIcon) ...[
            Icon(
              _getIcon(),
              color: _getBorderColor(),
              size: 20,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
          if (showCloseButton && onClose != null) ...[
            const SizedBox(width: 12),
            IconButton(
              icon: Icon(
                Icons.close,
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                size: 20,
              ),
              onPressed: onClose,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 24,
                minHeight: 24,
              ),
            ),
          ],
        ],
      ),
    );
  }
}