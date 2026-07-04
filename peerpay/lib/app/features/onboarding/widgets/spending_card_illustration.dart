import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/theme/colors.dart';

class SpendingCardIllustration extends StatelessWidget {
  const SpendingCardIllustration({super.key});

  // Safe manual currency formatter that avoids needing the 'intl' package
  String _formatCurrency(double value) {
    String strVal = value.toStringAsFixed(2);
    List<String> parts = strVal.split('.');
    String wholePart = parts[0];
    String decimalPart = parts[1];
    
    String formattedWhole = '';
    int count = 0;
    for (int i = wholePart.length - 1; i >= 0; i--) {
      if (count == 3) {
        formattedWhole = ',$formattedWhole';
        count = 0;
      }
      formattedWhole = '${wholePart[i]}$formattedWhole';
      count++;
    }
    
    return '₦$formattedWhole.$decimalPart';
  }

  @override
  Widget build(BuildContext context) {
    // Single TweenAnimationBuilder drives all synchronized animations inside the card!
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2000), // Smooth 2s dramatic intro
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.getBackground(context), 
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: AppColors.getDivider(context),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Section: Balance
              Padding(
                padding: EdgeInsets.only(top: 36.h, bottom: 28.h),
                child: Column(
                  children: [
                    Text(
                      "TOTAL BALANCE",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    // Synchronized Counting Animation
                    Text(
                      _formatCurrency(1250000.00 * animValue),
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.getPrimaryText(context),
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Section: Breakdown
              Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context), 
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20.r),
                    bottomRight: Radius.circular(20.r),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: AppColors.getDivider(context),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "SPENDING BREAKDOWN",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _buildBreakdownItem(
                      context,
                      icon: Icons.restaurant_outlined, 
                      title: "Food",
                      targetAmount: 245000.00,
                      targetProgress: 0.65,
                      animValue: animValue,
                    ),
                    SizedBox(height: 16.h),
                    _buildBreakdownItem(
                      context,
                      icon: Icons.directions_bus_outlined,
                      title: "Transport",
                      targetAmount: 110000.00,
                      targetProgress: 0.35,
                      animValue: animValue,
                    ),
                    SizedBox(height: 16.h),
                    _buildBreakdownItem(
                      context,
                      icon: Icons.sensors,
                      title: "Data",
                      targetAmount: 190000.00,
                      targetProgress: 0.55,
                      animValue: animValue,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreakdownItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required double targetAmount,
    required double targetProgress,
    required double animValue,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 16.sp, color: AppColors.getSecondaryText(context)),
            SizedBox(width: 8.w),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.getPrimaryText(context),
              ),
            ),
            const Spacer(),
            // Synchronized Counting Animation
            Text(
              _formatCurrency(targetAmount * animValue),
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.getSecondaryText(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        // Progress Bar expanding smoothly based on the tween value
        Stack(
          children: [
            Container(
              height: 8.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.getDivider(context),
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                return Container(
                  height: 8.h,
                  width: constraints.maxWidth * (targetProgress * animValue),
                  decoration: BoxDecoration(
                    color: AppColors.getSecondaryText(context), 
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
