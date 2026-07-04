import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:peerpay/app/core/widgets/buttons.dart';
import 'package:peerpay/app/theme/colors.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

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
              IconButton(
                icon: const Icon(Icons.arrow_back),
                color: AppColors.getPrimaryText(context),
                onPressed: () => context.go('/login'),
              ),
              const Spacer(),
              Text(
                "Reset Password",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Enter your email to receive reset instructions.",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.sp,
                  color: AppColors.getSecondaryText(context),
                ),
              ),
              const Spacer(),
              Button(
                text: "Back to Login",
                border: false,
                onTap: () {
                  context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
