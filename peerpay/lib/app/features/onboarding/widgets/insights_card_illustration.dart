import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/theme/colors.dart';

class InsightsCardIllustration extends StatelessWidget {
  const InsightsCardIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2000), // Smooth 2s dramatic intro
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Container(
          width: double.infinity,
          height: 341.h, // Locked height for absolute consistency with cards 1 & 2
          decoration: BoxDecoration(
            color: AppColors.getBackground(context), 
            borderRadius: BorderRadius.circular(20.r), // Using matching 20.r radius
            border: Border.all(
              color: AppColors.getDivider(context),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon fading and sliding up smoothly
              Opacity(
                opacity: animValue,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - animValue)),
                  child: Icon(
                    Icons.fastfood, // Built-in icon perfectly matches Food & Drink
                    size: 72.sp,
                    color: AppColors.getSecondaryText(context).withOpacity(0.5),
                  ),
                ),
              ),
              
              SizedBox(height: 32.h),
              
              Text(
                "MONTHLY PEER COMPARISON",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                  color: AppColors.getSecondaryText(context),
                ),
              ),
              
              SizedBox(height: 8.h),
              
              // Animated Number Counter
              Text(
                "+${(31 * animValue).toInt()}% ↑",
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 46.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getNegative(context), // Dynamic red warning color
                  letterSpacing: -2,
                ),
              ),
              
              SizedBox(height: 12.h),
              
              Text(
                "Higher than your peers\non Food & Drink",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getPrimaryText(context),
                  height: 1.4,
                ),
              ),
              
              SizedBox(height: 12.h),
              
              Text(
                "Consider tracking this category\nmore closely.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.getSecondaryText(context),
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
