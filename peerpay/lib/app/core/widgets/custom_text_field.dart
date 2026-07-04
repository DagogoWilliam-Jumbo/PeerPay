import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/theme/colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final bool obscureText;
  final int? maxLength;
  final int? maxLines;
  final double? fontSize;
  final bool? readOnly;
  final Color? enabledBorderColor;
  final Color? focusedBorderColor;
  final String? errorText;
  final String? helperText;
  final TextInputType? textType;
  final TextInputAction? textAction;
  final double? paddingHeight;
  final double? paddingWidth;
  final List<String>? autofillHints;
  final bool autoCorrect;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final bool? enabled;
  final Widget? prefix;
  final Widget? suffix;

  const CustomTextField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hintText,
    this.obscureText = false,
    this.maxLength,
    this.maxLines = 1,
    this.fontSize,
    this.readOnly,
    this.enabledBorderColor,
    this.focusedBorderColor,
    this.errorText,
    this.helperText,
    this.textType,
    this.textAction,
    this.paddingHeight,
    this.paddingWidth,
    this.autofillHints,
    this.autoCorrect = true,
    this.onChanged,
    this.onSubmitted,
    this.enabled,
    this.prefix,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final bool isReadOnly = readOnly ?? false;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      maxLength: maxLength,
      maxLines: maxLines,
      readOnly: isReadOnly,
      keyboardType: textType,
      textInputAction: textAction,
      autofillHints: autofillHints,
      autocorrect: autoCorrect,
      enabled: enabled,
      style: TextStyle(
        color: isReadOnly
            ? AppColors.getSecondaryText(context)
            : AppColors.getPrimaryText(context),
        fontSize: fontSize ?? 15.sp, // Default to 15.sp to match login design
        fontFamily: 'Inter', // Strictly use primary Inter font
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppColors.getSecondaryText(context).withOpacity(0.4),
          fontFamily: 'Inter',
          fontSize: 15.sp,
        ),
        // Use prefixIcon and suffixIcon for clean icon alignment on the edges
        prefixIcon: prefix,
        suffixIcon: suffix,
        errorText: errorText,
        helper: helperText != null
            ? Row(
                children: [
                  Icon(
                    CupertinoIcons.info,
                    size: 12.sp,
                    color: AppColors.getSecondaryText(context),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    helperText!,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.getSecondaryText(context),
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              )
            : null,
        filled: true,
        fillColor: isReadOnly
            ? AppColors.getDivider(context).withOpacity(0.3)
            : AppColors.getSurface(context),
        contentPadding: EdgeInsets.symmetric(
          horizontal: paddingWidth ?? 16.w,
          vertical: paddingHeight ?? 14.h,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r), // standard 12.r radius for PeerPay
          borderSide: BorderSide(
            color: isReadOnly
                ? AppColors.getDivider(context).withOpacity(0.5)
                : (enabledBorderColor ?? AppColors.getDivider(context)),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: isReadOnly
                ? AppColors.getDivider(context).withOpacity(0.5)
                : (focusedBorderColor ?? AppColors.getPrimaryText(context)),
            width: 1,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.getNegative(context), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.getNegative(context), width: 1),
        ),
      ),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}
