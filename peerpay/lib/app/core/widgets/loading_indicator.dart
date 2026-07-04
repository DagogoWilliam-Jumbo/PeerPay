import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/core/navigation/root_navigator.dart';
import 'package:peerpay/app/theme/colors.dart';

class PeerPayLoader extends StatefulWidget {
  final double height;
  final double barWidth;
  final Color? color;
  final double? value; // Optional progress value [0, 1] to drive height manually

  const PeerPayLoader({
    super.key,
    this.height = 40,
    this.barWidth = 6,
    this.color,
    this.value,
  });

  static bool _dialogVisible = false;

  /// Displays the loader inside a clean fullscreen modal dialog.
  ///
  /// Do not `await` this before async work — [showDialog]'s future completes only
  /// when the dialog is popped. Call [hide] when work finishes instead.
  static void show(BuildContext context, {String? message}) {
    if (_dialogVisible) return;

    final navigatorContext = rootNavigatorKey.currentContext ?? context;
    _dialogVisible = true;

    showDialog<void>(
      context: navigatorContext,
      useRootNavigator: true,
      barrierDismissible: false,
      barrierColor: AppColors.getBackground(context).withOpacity(0.8),
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PeerPayLoader(height: 50, barWidth: 8),
                if (message != null) ...[
                  SizedBox(height: 24.h),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getPrimaryText(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ).whenComplete(() => _dialogVisible = false);
  }

  /// Closes the currently active loader dialog (safe after widget dispose).
  static void hide([BuildContext? context]) {
    if (!_dialogVisible) return;

    NavigatorState? navigator = rootNavigatorKey.currentState;
    if (navigator == null && context != null) {
      navigator = Navigator.of(context, rootNavigator: true);
    }

    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    }
    _dialogVisible = false;
  }

  @override
  State<PeerPayLoader> createState() => _PeerPayLoaderState();
}

class _PeerPayLoaderState extends State<PeerPayLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (widget.value == null) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant PeerPayLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value == null) {
        if (!_controller.isAnimating) {
          _controller.repeat();
        }
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.color ?? AppColors.getPrimaryText(context);
    final baseHeight = widget.height.h;
    final w = widget.barWidth.w;

    Widget buildBars(double t) {
      return SizedBox(
        height: baseHeight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(3, (index) {
            final double minH = baseHeight * 0.25;
            final double maxAdd = baseHeight * 0.75;
            
            double h;
            if (index == 0) {
              h = minH + maxAdd * (0.5 + 0.5 * math.sin(t * 2 * math.pi));
            } else if (index == 1) {
              h = minH + maxAdd * (0.5 + 0.5 * math.cos(t * 2 * math.pi));
            } else {
              h = minH + maxAdd * (0.5 + 0.5 * math.sin(t * 2 * math.pi + (math.pi / 4)));
            }

            return Container(
              width: w,
              height: h,
              margin: EdgeInsets.symmetric(horizontal: (w * 0.4)),
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(w * 0.5),
              ),
            );
          }),
        ),
      );
    }

    if (widget.value != null) {
      // Map progress value (0-1) to multiple cycles so it oscillates fast
      final t = widget.value! * 6.0;
      return buildBars(t);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return buildBars(_controller.value);
      },
    );
  }
}
