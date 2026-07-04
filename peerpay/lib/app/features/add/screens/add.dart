import 'package:flutter/material.dart';
import 'package:peerpay/app/theme/colors.dart';

class AddScreen extends StatelessWidget {
  const AddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: Center(
        child: Text(
          "Add Screen",
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.getPrimaryText(context),
          ),
        ),
      ),
    );
  }
}
