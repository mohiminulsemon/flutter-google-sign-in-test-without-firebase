import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AuthenticationStatusWidget extends StatelessWidget {
  final bool isAuthenticated;
  final bool isLoading;

  const AuthenticationStatusWidget({
    Key? key,
    required this.isAuthenticated,
    required this.isLoading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: _getStatusColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor().withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            SizedBox(
              width: 5.w,
              height: 5.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
              ),
            )
          else
            CustomIconWidget(
              iconName: isAuthenticated ? 'check_circle' : 'cancel',
              color: _getStatusColor(),
              size: 5.w,
            ),
          SizedBox(width: 3.w),
          Flexible(
            child: Text(
              _getStatusText(),
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: _getStatusColor(),
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    if (isLoading) return AppTheme.lightTheme.colorScheme.primary;
    return isAuthenticated
        ? AppTheme.lightTheme.colorScheme.secondary
        : AppTheme.lightTheme.colorScheme.outline;
  }

  String _getStatusText() {
    if (isLoading) return 'Authenticating...';
    return isAuthenticated ? 'Authenticated' : 'Not Authenticated';
  }
}
