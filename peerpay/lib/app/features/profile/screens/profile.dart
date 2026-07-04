import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/services/auth_service.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/data/services/test_data_service.dart';
import 'package:peerpay/app/features/profile/widgets/edit_profile_bottom_sheet.dart';
import 'package:peerpay/app/features/profile/widgets/theme_selection_bottom_sheet.dart';
import 'package:peerpay/app/features/profile/widgets/avatar_selection_bottom_sheet.dart';
import 'package:peerpay/app/theme/colors.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showEditBottomSheet(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return EditProfileBottomSheet(user: user);
      },
    );
  }

  void _showThemeBottomSheet(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ThemeSelectionBottomSheet(user: user);
      },
    );
  }

  void _showAvatarBottomSheet(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AvatarSelectionBottomSheet(user: user);
      },
    );
  }

  String _getThemeLabel(String themePref) {
    switch (themePref) {
      case 'light':
        return 'Light Mode';
      case 'dark':
        return 'Dark Mode';
      default:
        return 'System Default';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user == null) {
              return const Center(child: Text("No user profile found."));
            }

            final name = user.displayName ?? "User";
            final level = user.yearOfStudy?.label ?? "Not Set";
            final faculty = user.faculty?.slug?.toUpperCase() ?? "Not Set";
            final income = user.incomeRange?.label ?? "Not Set";

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              children: [
                _buildHeader(context),
                SizedBox(height: 32.h),
                _buildIdentityCard(context, user),
                SizedBox(height: 48.h),
                
                _buildSectionLabel(context, "PEER GROUP"),
                _buildSettingsGroup(
                  context,
                  children: [
                    _buildInfoRow(context, "Year of Study", level),
                    _buildInfoRow(context, "Faculty", faculty),
                    _buildInfoRow(context, "Income Range", income, isLast: true),
                  ],
                ),
                SizedBox(height: 32.h),

                _buildSectionLabel(context, "SETTINGS"),
                _buildSettingsGroup(
                  context,
                  children: [
                    _buildActionRow(
                      context,
                      Icons.palette_outlined,
                      "Theme",
                      _getThemeLabel(user.themePreference),
                      onTap: () => _showThemeBottomSheet(context, user),
                    ),
                    _buildActionRow(
                      context,
                      Icons.person_outline_rounded,
                      "Edit Profile",
                      null,
                      isLast: true,
                      onTap: () => _showEditBottomSheet(context, user),
                    ),
                  ],
                ),
                SizedBox(height: 32.h),

                _buildSectionLabel(context, "SUPPORT"),
                _buildSettingsGroup(
                  context,
                  children: [
                    _buildActionRow(
                      context,
                      Icons.lock_outline_rounded,
                      "Privacy Information",
                      null,
                      onTap: () {},
                    ),
                    _buildActionRow(
                      context,
                      Icons.info_outline_rounded,
                      "About PeerPay",
                      null,
                      isLast: true,
                      onTap: () {},
                    ),
                  ],
                ),
                SizedBox(height: 48.h),

                _buildLogoutButton(context),
                SizedBox(height: 40.h),
                
                if (kDebugMode) ...[
                  _buildGenerateDataButton(context),
                  SizedBox(height: 40.h),
                ],
              ],
            );
          },
          loading: () => Center(child: PeerPayLoader()),
          error: (err, stack) => Center(child: Text("Error: $err")),
        ),
      ),
    );
  }

  // ===========================================================================
  // WIDGET BUILDERS
  // ===========================================================================

  Widget _buildHeader(BuildContext context) {
    return Text(
      "Profile",
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 24.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.getPrimaryText(context),
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildIdentityCard(BuildContext context, UserModel user) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _showAvatarBottomSheet(context, user),
          child: Stack(
            children: [
              Container(
                width: 88.w,
                height: 88.w,
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.getDivider(context),
                    width: 1,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    user.avatarPath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppColors.getPrimaryText(context),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.getSurface(context),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: 14.sp,
                    color: AppColors.getSurface(context),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          user.displayName ?? "User",
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.getPrimaryText(context),
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          user.yearOfStudy?.label ?? "Not Set",
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.sp,
            color: AppColors.getSecondaryText(context),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, bottom: 8.h),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.getSecondaryText(context).withOpacity(0.6),
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(BuildContext context, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String title, String value, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15.sp,
                  color: AppColors.getSecondaryText(context),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            color: AppColors.getDivider(context).withOpacity(0.5),
            height: 1,
            indent: 16.w,
            endIndent: 16.w,
          ),
      ],
    );
  }

  Widget _buildActionRow(
    BuildContext context, 
    IconData icon, 
    String title, 
    String? trailingText, 
    {bool isLast = false,
    required VoidCallback onTap,}
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(isLast ? 0 : 16.r),
          bottom: Radius.circular(isLast ? 16.r : 0),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Row(
                children: [
                  Icon(icon, size: 20.sp, color: AppColors.getPrimaryText(context)),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getPrimaryText(context),
                      ),
                    ),
                  ),
                  if (trailingText != null) ...[
                    Text(
                      trailingText,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.sp,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20.sp,
                    color: AppColors.getSecondaryText(context).withOpacity(0.5),
                  ),
                ],
              ),
            ),
            if (!isLast)
              Divider(
                color: AppColors.getDivider(context).withOpacity(0.5),
                height: 1,
                indent: 48.w,
                endIndent: 16.w,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => AuthService.signOut(),
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          splashFactory: NoSplash.splashFactory,
        ),
        child: Text(
          "Log Out",
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.getNegative(context).withOpacity(0.8),
          ),
        ),
      ),
    );
  }

  Widget _buildGenerateDataButton(BuildContext context) {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.getPrimaryText(context),
          foregroundColor: AppColors.getSurface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        onPressed: () async {
          final service = TestDataService();
          await service.generateTestData();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Test data generated successfully!')),
            );
          }
        },
        child: Text(
          "Generate Test Data",
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
