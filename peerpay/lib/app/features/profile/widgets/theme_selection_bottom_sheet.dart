import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/theme/colors.dart';

class ThemeSelectionBottomSheet extends ConsumerWidget {
  final UserModel user;

  const ThemeSelectionBottomSheet({super.key, required this.user});

  void _selectTheme(BuildContext context, WidgetRef ref, String theme) async {
    try {
      await ref.read(userServiceProvider).updateThemePreference(
            uid: user.id,
            themePreference: theme,
          );
      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Failed to update theme",
              style: TextStyle(fontFamily: 'Inter'),
            ),
            backgroundColor: AppColors.getNegative(context),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20.w),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = user.themePreference;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Appearance Theme",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getPrimaryText(context),
                    letterSpacing: -0.5,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: AppColors.getSecondaryText(context)),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            SizedBox(height: 24.h),
            _buildThemeOption(
              context,
              ref,
              title: "Light Mode",
              value: "light",
              isSelected: currentTheme == "light",
            ),
            SizedBox(height: 12.h),
            _buildThemeOption(
              context,
              ref,
              title: "Dark Mode",
              value: "dark",
              isSelected: currentTheme == "dark",
            ),
            SizedBox(height: 12.h),
            _buildThemeOption(
              context,
              ref,
              title: "System Default",
              value: "system",
              isSelected: currentTheme == "system",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String value,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => _selectTheme(context, ref, value),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.getPrimaryText(context).withOpacity(0.05) 
              : AppColors.getBackground(context),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected 
                ? AppColors.getPrimaryText(context).withOpacity(0.1) 
                : AppColors.getDivider(context),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15.sp,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                color: AppColors.getPrimaryText(context),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.getPrimaryText(context),
                size: 20.sp,
              ),
          ],
        ),
      ),
    );
  }
}
