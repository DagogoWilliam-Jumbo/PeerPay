import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:peerpay/app/core/widgets/buttons.dart';
import 'package:peerpay/app/theme/colors.dart';
import 'package:peerpay/app/features/onboarding/widgets/spending_card_illustration.dart';

class FirstScreenOnboarding extends StatelessWidget {
  const FirstScreenOnboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40.h),

              // Onboarding Header Title (Inter SemiBold 600)
              Text(
                "Understand\nHow You\nSpend",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                  letterSpacing: -1,
                  color: AppColors.getPrimaryText(context),
                ),
              ),

              SizedBox(height: 16.h),

              // Onboarding Subtitle Description (Inter Regular 400)
              Text(
                "Track your income and expenses in a\nsimple, clear way.",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                  color: AppColors.getSecondaryText(context),
                ),
              ),

              const Spacer(),
              
              // The fully coded spending card illustration
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 42.w),
                  child: const SpendingCardIllustration(),
                ),
              ),
              
              const Spacer(),

              // Continue Action Button (Inter Medium 500, monochrome)
              Button(
                text: "Continue",
                border: false,
                paddingTop:
                    16.h, // Gives it a comfortable height fitting 52px total
                onTap: () {
                  context.go('/onboarding2');
                },
              ),

              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }
}
