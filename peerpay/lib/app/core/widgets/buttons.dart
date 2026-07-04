import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/theme/colors.dart';

// ===========================================================================
// 1. STANDARD BUTTON
// ===========================================================================
class Button extends StatelessWidget {
  final String text;
  final Color? color;
  final Color? textColor;
  final bool border;
  final bool disabled;
  final double? paddingWidth;
  final double? paddingTop;
  final double? fontSize;
  final FontWeight? fontWeight;
  final String? fontFamily;
  final bool isLoading;
  final String? loadingText;
  final Function()? onTap;

  const Button({
    super.key,
    this.color,
    this.textColor,
    required this.border,
    this.disabled = false,
    required this.text,
    this.paddingWidth,
    required this.onTap,
    this.fontWeight,
    this.paddingTop,
    this.fontSize,
    this.fontFamily,
    this.isLoading = false,
    this.loadingText,
  });

  void _handleTap(String? text) {
    if (text != null) {
      final lower = text.toLowerCase();
      if (lower.contains('cop')) {
        HapticFeedback.heavyImpact();
      } else if (lower.contains('follow') && !lower.contains('unfollow')) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    } else {
      HapticFeedback.selectionClick();
    }
    if (onTap != null) onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    final bgColor = disabled
        ? (isLight
              ? AppColors.dividerLight.withOpacity(0.5)
              : AppColors.dividerDark.withOpacity(0.5))
        : border
        ? Colors.transparent
        : color ?? AppColors.getPrimaryText(context);

    final txtColor = disabled
        ? (isLight ? AppColors.secondaryTextLight : AppColors.secondaryTextDark)
        : border
        ? color ?? AppColors.getPrimaryText(context)
        : textColor ?? AppColors.getSurface(context);

    final showBorder = disabled
        ? Border.all(color: Colors.transparent, width: 0)
        : Border.all(
            color: border
                ? color ?? AppColors.getPrimaryText(context)
                : Colors.transparent,
            width: border ? 1 : 0,
          );

    return GestureDetector(
      onTap: (disabled || isLoading) ? null : () => _handleTap(text),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: paddingWidth ?? 20.w,
          vertical: paddingTop ?? 14.h,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(
            12.r,
          ), // Elevated 12.r standard border radius
          border: showBorder,
        ),
        child: Center(
          child: isLoading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 18.h, width: 24.w, child: PeerPayLoader(height: 18, barWidth: 2)),
                    if (loadingText != null) ...[
                      SizedBox(width: 8.w),
                      Text(
                        loadingText!,
                        style: TextStyle(
                          overflow: TextOverflow.ellipsis,
                          fontFamily: fontFamily ?? 'Inter',
                          color: txtColor,
                          fontWeight: fontWeight ?? FontWeight.w500,
                          fontSize: fontSize ?? 16.sp,
                        ),
                      ),
                    ],
                  ],
                )
              : Text(
                  text,
                  style: TextStyle(
                    overflow: TextOverflow.ellipsis,
                    fontFamily: fontFamily ?? 'Inter',
                    color: txtColor,
                    fontWeight: fontWeight ?? FontWeight.w500,
                    fontSize: fontSize ?? 16.sp,
                  ),
                ),
        ),
      ),
    );
  }
}

// ===========================================================================
// 2. ROW BUTTON (Text on Left, Text/Value on Right)
// ===========================================================================
class ButtonRow extends StatelessWidget {
  final String text;
  final String? text2;
  final Color? color;
  final Color? textColor;
  final bool border;
  final bool disabled;
  final double? paddingWidth;
  final double? paddingTop;
  final double? fontSize;
  final String? fontFamily;
  final Function()? onTap;

  const ButtonRow({
    super.key,
    this.color,
    this.textColor,
    required this.border,
    this.disabled = false,
    required this.text,
    this.paddingWidth,
    required this.onTap,
    this.paddingTop,
    this.fontSize,
    this.fontFamily,
    this.text2,
  });

  void _handleTap() {
    HapticFeedback.selectionClick();
    if (onTap != null) onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    final bgColor = disabled
        ? (isLight
              ? AppColors.dividerLight.withOpacity(0.5)
              : AppColors.dividerDark.withOpacity(0.5))
        : border
        ? Colors.transparent
        : color ?? AppColors.getPrimaryText(context);

    final txtColor = disabled
        ? (isLight ? AppColors.secondaryTextLight : AppColors.secondaryTextDark)
        : border
        ? color ?? AppColors.getPrimaryText(context)
        : textColor ?? AppColors.getSurface(context);

    final showBorder = disabled
        ? Border.all(color: Colors.transparent, width: 0)
        : Border.all(
            color: border
                ? color ?? AppColors.getPrimaryText(context)
                : Colors.transparent,
            width: border ? 1 : 0,
          );

    return GestureDetector(
      onTap: disabled ? null : _handleTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: paddingWidth ?? 20.w,
          vertical: paddingTop ?? 14.h,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
          border: showBorder,
        ),
        child: Center(
          child: Row(
            children: [
              Text(
                text,
                style: TextStyle(
                  overflow: TextOverflow.ellipsis,
                  fontFamily: fontFamily ?? 'Inter',
                  color: txtColor,
                  fontWeight: FontWeight.w500,
                  fontSize: fontSize ?? 16.sp,
                ),
              ),
              const Spacer(),
              text2 != null
                  ? Text(
                      text2!,
                      style: TextStyle(
                        overflow: TextOverflow.ellipsis,
                        fontFamily: fontFamily ?? 'Inter',
                        color: txtColor,
                        fontWeight: FontWeight.w500,
                        fontSize: fontSize ?? 16.sp,
                      ),
                    )
                  : const SizedBox(),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// 3. ICON BUTTON (IconData + Text)
// ===========================================================================
class ButtonIcon extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;
  final Color? textColor;
  final Color? iconColor;
  final bool border;
  final bool disabled;
  final double? sizedBoxWidth;
  final double? paddingWidth;
  final double? paddingTop;
  final double? fontSize;
  final FontWeight? fontWeight;
  final String? fontFamily;
  final double? iconHeight;
  final double? borderRadius;
  final Function()? onTap;

  const ButtonIcon({
    super.key,
    required this.text,
    required this.icon,
    this.color,
    this.textColor,
    this.iconColor,
    required this.border,
    this.disabled = false,
    this.paddingWidth,
    this.paddingTop,
    this.fontSize,
    this.fontWeight,
    this.fontFamily,
    this.iconHeight,
    this.borderRadius,
    this.onTap,
    this.sizedBoxWidth,
  });

  void _handleTap() {
    HapticFeedback.selectionClick();
    if (onTap != null) onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    final bgColor = disabled
        ? (isLight
              ? AppColors.dividerLight.withOpacity(0.5)
              : AppColors.dividerDark.withOpacity(0.5))
        : border
        ? Colors.transparent
        : color ?? AppColors.getPrimaryText(context);

    final effectiveIconColor =
        iconColor ??
        (disabled
            ? (isLight
                  ? AppColors.secondaryTextLight
                  : AppColors.secondaryTextDark)
            : border
            ? color ?? AppColors.getPrimaryText(context)
            : AppColors.getSurface(context));

    final txtColor =
        textColor ??
        (disabled
            ? (isLight
                  ? AppColors.secondaryTextLight
                  : AppColors.secondaryTextDark)
            : border
            ? color ?? AppColors.getPrimaryText(context)
            : AppColors.getSurface(context));

    final showBorder = disabled
        ? Border.all(color: Colors.transparent, width: 0)
        : Border.all(
            color: border
                ? color ?? AppColors.getPrimaryText(context)
                : Colors.transparent,
            width: border ? 1 : 0,
          );

    return GestureDetector(
      onTap: disabled ? null : _handleTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: paddingWidth ?? 20.w,
          vertical: paddingTop ?? 14.h,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
          border: showBorder,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: iconHeight ?? 16, color: effectiveIconColor),
            SizedBox(width: sizedBoxWidth ?? 8.w),
            Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily ?? 'Inter',
                color: txtColor,
                fontWeight: fontWeight ?? FontWeight.w500,
                fontSize: fontSize ?? 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 4. ICON PATH BUTTON (SVG + Text)
// ===========================================================================
class ButtonIconPath extends StatelessWidget {
  final String text;
  final String iconPath;
  final Color? color;
  final Color? borderColor;
  final bool noColor;
  final bool border;
  final bool disabled;
  final double? sizedBoxWidth;
  final double? paddingWidth;
  final double? paddingTop;
  final double? fontSize;
  final FontWeight? fontWeight;
  final String? fontFamily;
  final double? iconHeight;
  final Function()? onTap;

  const ButtonIconPath({
    super.key,
    required this.text,
    required this.iconPath,
    this.color,
    this.borderColor,
    this.noColor = false,
    required this.border,
    this.disabled = false,
    this.paddingWidth,
    this.paddingTop,
    this.fontSize,
    this.fontWeight,
    this.fontFamily,
    this.iconHeight,
    this.onTap,
    this.sizedBoxWidth,
  });

  void _handleTap() {
    HapticFeedback.selectionClick();
    if (onTap != null) onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    final bgColor = disabled
        ? (isLight
              ? AppColors.dividerLight.withOpacity(0.5)
              : AppColors.dividerDark.withOpacity(0.5))
        : border
        ? Colors.transparent
        : color ?? AppColors.getPrimaryText(context);

    final iconColor = disabled
        ? (isLight ? AppColors.secondaryTextLight : AppColors.secondaryTextDark)
        : noColor
        ? null
        : (border
              ? color ?? AppColors.getPrimaryText(context)
              : AppColors.getSurface(context));

    final txtColor = disabled
        ? (isLight ? AppColors.secondaryTextLight : AppColors.secondaryTextDark)
        : border
        ? color ?? AppColors.getPrimaryText(context)
        : AppColors.getSurface(context);

    final showBorder = disabled
        ? Border.all(color: Colors.transparent, width: 0)
        : Border.all(
            color: borderColor ?? color ?? AppColors.getPrimaryText(context),
            width: border ? 1 : 0,
          );

    return GestureDetector(
      onTap: disabled ? null : _handleTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: paddingWidth ?? 20.w,
          vertical: paddingTop ?? 14.h,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
          border: showBorder,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconPath,
              height: iconHeight ?? 16.h,
              color: iconColor,
            ),
            SizedBox(width: sizedBoxWidth ?? 8.w),
            Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily ?? 'Inter',
                color: txtColor,
                fontWeight: fontWeight ?? FontWeight.w500,
                fontSize: fontSize ?? 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 5. ICON ONLY BUTTON
// ===========================================================================
class ButtonIconOnly extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double? iconHeight;
  final bool border;
  final bool disabled;
  final double? paddingWidth;
  final double? paddingTop;
  final Function()? onTap;

  const ButtonIconOnly({
    super.key,
    this.color,
    required this.border,
    this.disabled = false,
    required this.icon,
    this.paddingWidth,
    required this.onTap,
    this.paddingTop,
    this.iconHeight,
  });

  void _handleTap() {
    HapticFeedback.selectionClick();
    if (onTap != null) onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    final bgColor = disabled
        ? (isLight
              ? AppColors.dividerLight.withOpacity(0.5)
              : AppColors.dividerDark.withOpacity(0.5))
        : border
        ? Colors.transparent
        : color ?? AppColors.getPrimaryText(context);

    final iconColor = disabled
        ? (isLight ? AppColors.secondaryTextLight : AppColors.secondaryTextDark)
        : border
        ? color ?? AppColors.getPrimaryText(context)
        : AppColors.getSurface(context);

    final showBorder = disabled
        ? Border.all(color: Colors.transparent, width: 0)
        : Border.all(
            color: border
                ? color ?? AppColors.getPrimaryText(context)
                : Colors.transparent,
            width: border ? 1 : 0,
          );

    return GestureDetector(
      onTap: disabled ? null : _handleTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: paddingWidth ?? 20.w,
          vertical: paddingTop ?? 14.h,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
          border: showBorder,
        ),
        child: Center(
          child: Icon(icon, size: iconHeight ?? 16, color: iconColor),
        ),
      ),
    );
  }
}
