import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:peerpay/app/core/providers/bottom_provider.dart';
import 'package:peerpay/app/features/home/screens/home.dart';
import 'package:peerpay/app/features/transactions/screens/transactions.dart';
import 'package:peerpay/app/features/add/screens/add.dart';
import 'package:peerpay/app/features/add/widgets/add_transaction_bottom_sheet.dart';
import 'package:peerpay/app/features/benchmarks/screens/benchmarks.dart';
import 'package:peerpay/app/features/profile/screens/profile.dart';
import 'package:peerpay/app/theme/colors.dart';

class _BottomBarTab {
  final String label;
  final String iconPath;
  final String activeIconPath;
  final Widget screen;

  _BottomBarTab({
    required this.label,
    required this.iconPath,
    required this.activeIconPath,
    required this.screen,
  });
}

class BottomBar extends ConsumerStatefulWidget {
  const BottomBar({super.key});

  @override
  ConsumerState<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends ConsumerState<BottomBar> {
  late final List<_BottomBarTab> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      _BottomBarTab(
        label: 'Home',
        iconPath: 'assets/icons/home-2.svg',
        activeIconPath: 'assets/icons/home-2-filled.svg',
        screen: const HomeScreen(),
      ),
      _BottomBarTab(
        label: 'Transactions',
        iconPath: 'assets/icons/arrow-swap-horizontal.svg',
        activeIconPath: 'assets/icons/arrow-swap-horizontal-bold.svg',
        screen: const TransactionsScreen(),
      ),
      _BottomBarTab(
        label: 'Add',
        iconPath: 'assets/icons/add.svg',
        activeIconPath: 'assets/icons/add.svg',
        screen: const AddScreen(),
      ),
      _BottomBarTab(
        label: 'Benchmarks',
        iconPath: 'assets/icons/chart-2.svg',
        activeIconPath: 'assets/icons/chart-2-bold.svg',
        screen: const BenchmarksScreen(),
      ),
      _BottomBarTab(
        label: 'Profile',
        iconPath: 'assets/icons/profile.svg',
        activeIconPath: 'assets/icons/frame-bold.svg',
        screen: const ProfileScreen(),
      ),
    ];
  }

  void _showAddTransactionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const AddTransactionBottomSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(currentIndexProvider);
    final screenPages = _tabs.map((t) => t.screen).toList();

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: screenPages),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          elevation: 0,
          currentIndex: currentIndex,
          onTap: (index) {
            HapticFeedback.selectionClick();
            if (index == 2) {
              _showAddTransactionBottomSheet(context);
            } else {
              ref.read(currentIndexProvider.notifier).state = index;
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.getBackground(context),
          selectedItemColor: AppColors.getPrimaryText(context),
          unselectedItemColor: AppColors.getSecondaryText(
            context,
          ).withOpacity(0.5),
          selectedLabelStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10.sp,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
          iconSize: 24.w,
          items: _tabs.map((tab) {
            final index = _tabs.indexOf(tab);
            final isSelected = index == currentIndex;
            final isAddButton = tab.label == 'Add';

            Widget iconWidget;

            if (isAddButton) {
              iconWidget = Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.getPrimaryText(context)
                      : AppColors.getSurface(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : AppColors.getDivider(context),
                    width: 1,
                  ),
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: Colors.black.withOpacity(0.06),
                  //     blurRadius: 8,
                  //     offset: const Offset(0, 3),
                  //   ),
                  // ],
                ),
                child: Center(
                  child: SvgPicture.asset(
                    isSelected ? tab.activeIconPath : tab.iconPath,
                    width: 20.w,
                    height: 20.h,
                    colorFilter: ColorFilter.mode(
                      isSelected
                          ? AppColors.getBackground(context)
                          : AppColors.getPrimaryText(context),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              );
            } else {
              iconWidget = SvgPicture.asset(
                isSelected ? tab.activeIconPath : tab.iconPath,
                width: 22.w,
                height: 22.h,
                colorFilter: ColorFilter.mode(
                  isSelected
                      ? AppColors.getPrimaryText(context)
                      : AppColors.getSecondaryText(context).withOpacity(0.4),
                  BlendMode.srcIn,
                ),
              );
            }

            return BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: iconWidget,
              ),
              label: isAddButton ? '' : tab.label,
            );
          }).toList(),
        ),
      ),
    );
  }
}
