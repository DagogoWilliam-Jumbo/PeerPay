import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/theme/colors.dart';

class CompareCardIllustration extends StatelessWidget {
  const CompareCardIllustration({super.key});

  // Manual currency formatter for whole numbers (₦12,000)
  String _formatCurrency(double value) {
    String strVal = value.toStringAsFixed(0);
    String formattedWhole = '';
    int count = 0;
    for (int i = strVal.length - 1; i >= 0; i--) {
      if (count == 3) {
        formattedWhole = ',$formattedWhole';
        count = 0;
      }
      formattedWhole = '${strVal[i]}$formattedWhole';
      count++;
    }
    return '₦$formattedWhole';
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2000), // Smooth 2s dramatic intro
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 48.h), // Adjusted to perfectly match SpendingCardIllustration height
          decoration: BoxDecoration(
            color: AppColors.getBackground(context), 
            borderRadius: BorderRadius.circular(20.r), // Using matching 20.r radius
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.08),
            //     blurRadius: 24,
            //     offset: const Offset(0, 12),
            //   ),
            // ],
            border: Border.all(
              color: AppColors.getDivider(context),
              width: 1,
            ),
          ),
          child: SizedBox(
            height: 245.h, // Fixes the outer container height so it doesn't grow during animation (padded slightly to prevent fractional overflow)
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // You Column
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 52.w,
                      height: 180.h * animValue,
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryText(context).withOpacity(0.85), // Dynamic primary text color bar
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      "You",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getPrimaryText(context),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatCurrency(205000 * animValue),
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                  ],
                ),
                
                // Middle Spacer with animated +41% label
                SizedBox(
                  width: 48.w,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Opacity(
                        opacity: animValue, // Fades in smoothly
                        child: Text(
                          "+41%",
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getSecondaryText(context),
                          ),
                        ),
                      ),
                      // Exactly positions the text above the "Peers" bar
                      SizedBox(height: (110.h * animValue) + 54.h), 
                    ],
                  ),
                ),

                // Peers Column
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 52.w,
                      height: 110.h * animValue,
                      decoration: BoxDecoration(
                        color: AppColors.getSecondaryText(context), // Dynamic secondary text color bar
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      "Peers",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getPrimaryText(context),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatCurrency(145000 * animValue),
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
