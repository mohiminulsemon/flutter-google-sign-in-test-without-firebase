import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DeveloperInfoWidget extends StatefulWidget {
  final GoogleSignInAccount? user;
  final String? accessToken;
  final String? idToken;

  const DeveloperInfoWidget({
    Key? key,
    this.user,
    this.accessToken,
    this.idToken,
  }) : super(key: key);

  @override
  State<DeveloperInfoWidget> createState() => _DeveloperInfoWidgetState();
}

class _DeveloperInfoWidgetState extends State<DeveloperInfoWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.user == null) return const SizedBox.shrink();

    return Container(
      width: 90.w,
      margin: EdgeInsets.only(top: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'code',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 5.w,
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      'Developer Information',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  CustomIconWidget(
                    iconName: _isExpanded ? 'expand_less' : 'expand_more',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 5.w,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(
              height: 1,
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoSection(
                    'Authentication Details',
                    [
                      _InfoItem('Server Auth Code',
                          widget.user?.serverAuthCode ?? 'Not available'),
                      _InfoItem('Photo URL',
                          widget.user?.photoUrl ?? 'Not available'),
                    ],
                  ),
                  if (widget.accessToken != null) ...[
                    SizedBox(height: 2.h),
                    _buildTokenSection('Access Token', widget.accessToken!),
                  ],
                  if (widget.idToken != null) ...[
                    SizedBox(height: 2.h),
                    _buildTokenSection('ID Token', widget.idToken!),
                  ],
                  SizedBox(height: 2.h),
                  _buildInfoSection(
                    'Testing Information',
                    [
                      _InfoItem('Timestamp', DateTime.now().toIso8601String()),
                      _InfoItem('Platform', Theme.of(context).platform.name),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<_InfoItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
        SizedBox(height: 1.h),
        ...items.map((item) => _buildInfoRow(item.label, item.value)),
      ],
    );
  }

  Widget _buildTokenSection(String title, String token) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ),
            InkWell(
              onTap: () => _copyToClipboard(token, title),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: EdgeInsets.all(1.w),
                child: CustomIconWidget(
                  iconName: 'copy',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 4.w,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surfaceTint
                .withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Text(
            token,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontSize: 10.sp,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontFamily: value.contains('http') || value.contains('@')
                    ? 'monospace'
                    : null,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text, String type) {
    Clipboard.setData(ClipboardData(text: text));
    Fluttertoast.showToast(
      msg: '$type copied to clipboard',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.inverseSurface,
      textColor: AppTheme.lightTheme.colorScheme.onInverseSurface,
    );
  }
}

class _InfoItem {
  final String label;
  final String value;

  _InfoItem(this.label, this.value);
}
