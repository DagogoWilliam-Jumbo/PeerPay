import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/theme/colors.dart';

class AvatarSelectionBottomSheet extends ConsumerWidget {
  final UserModel user;

  const AvatarSelectionBottomSheet({super.key, required this.user});

  void _selectAvatar(BuildContext context, WidgetRef ref, String avatarPath) async {
    try {
      await ref.read(userServiceProvider).updateAvatarPath(
            uid: user.id,
            avatarPath: avatarPath,
          );
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Profile picture updated successfully",
              style: TextStyle(fontFamily: 'Inter'),
            ),
            backgroundColor: AppColors.getPrimaryText(context),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20.w),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Failed to update profile picture",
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
    final currentAvatar = user.avatarPath;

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
                  "Choose Avatar",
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
            SizedBox(height: 32.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAvatarOption(
                  context,
                  ref,
                  avatarPath: 'assets/images/pfp-female.png',
                  label: "Female Avatar",
                  isSelected: currentAvatar == 'assets/images/pfp-female.png',
                ),
                _buildAvatarOption(
                  context,
                  ref,
                  avatarPath: 'assets/images/pfp-male.png',
                  label: "Male Avatar",
                  isSelected: currentAvatar == 'assets/images/pfp-male.png',
                ),
              ],
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarOption(
    BuildContext context,
    WidgetRef ref, {
    required String avatarPath,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _selectAvatar(context, ref, avatarPath),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 96.w,
                height: 96.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.getPrimaryText(context)
                        : AppColors.getDivider(context),
                    width: isSelected ? 3.w : 1.w,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isSelected ? 3.w : 0),
                  child: ClipOval(
                    child: Image.asset(
                      avatarPath,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(2.w),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.getPrimaryText(context),
                      size: 24.sp,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? AppColors.getPrimaryText(context)
                  : AppColors.getSecondaryText(context),
            ),
          ),
        ],
      ),
    );
  }
}
