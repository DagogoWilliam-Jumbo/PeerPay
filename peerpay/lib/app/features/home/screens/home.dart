import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/data/models/firebase/insight_model.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';
import 'package:peerpay/app/data/services/insight_service.dart';
import 'package:peerpay/app/data/services/transaction_service.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/features/add/widgets/add_transaction_bottom_sheet.dart';
import 'package:peerpay/app/theme/colors.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _formatCurrency(int kobo) {
    final double amount = kobo.abs() / 100.0;
    final int naira = amount.toInt();
    final koboPart = kobo.abs() % 100;

    final cleanNairaStr = naira.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );

    final prefix = kobo < 0 ? "-₦" : "₦";

    if (koboPart == 0) {
      return '$prefix$cleanNairaStr';
    } else {
      return '$prefix$cleanNairaStr.${koboPart.toString().padLeft(2, '0')}';
    }
  }

  void _showAddBottomSheet(BuildContext context, bool isIncome) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddTransactionBottomSheet(initialIsIncome: isIncome);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(userTransactionsStreamProvider);
    final insightsAsync = ref.watch(currentUserInsightsStreamProvider);
    final userAsync = ref.watch(currentUserStreamProvider);

    return transactionsAsync.when(
      data: (transactions) {
        final now = DateTime.now();
        final currentMonthTransactions = transactions.where((tx) {
          return tx.transactionDate.year == now.year &&
              tx.transactionDate.month == now.month;
        }).toList();

        // Income & Expenses calculation
        final incomeKobo = currentMonthTransactions
            .where((tx) => tx.type == TransactionType.income)
            .fold<int>(0, (sum, tx) => sum + tx.amountKobo);

        final expensesKobo = currentMonthTransactions
            .where((tx) => tx.type == TransactionType.expense)
            .fold<int>(0, (sum, tx) => sum + tx.amountKobo);

        final balanceKobo = incomeKobo - expensesKobo;

        // Group expenses by category
        final Map<TransactionCategory, int> categorySpends = {};
        for (final tx in currentMonthTransactions) {
          if (tx.type == TransactionType.expense && tx.category != null) {
            categorySpends[tx.category!] =
                (categorySpends[tx.category!] ?? 0) + tx.amountKobo;
          }
        }

        // Sort spends descending to highlight top 3
        final sortedSpends = categorySpends.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final top3Spends = sortedSpends.take(3).toList();
        final insights = insightsAsync.asData?.value ?? [];
        final user = userAsync.asData?.value;
        final avatarPath = user?.avatarPath ?? 'assets/images/pfp-female.png';

        return Scaffold(
          backgroundColor: AppColors.getBackground(context),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context, avatarPath),
                  SizedBox(height: 32.h),
                  _buildBalanceCard(
                    context,
                    balanceKobo,
                    incomeKobo,
                    expensesKobo,
                  ),
                  SizedBox(height: 32.h),
                  _buildSpendingOverview(context, top3Spends, expensesKobo),
                  SizedBox(height: 32.h),
                  _buildInsights(context, insights),
                  SizedBox(height: 32.h),
                  _buildQuickActions(context),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => _buildLoadingState(context),
      error: (err, stack) => _buildErrorState(context, err.toString()),
    );
  }

  // 1️⃣ HEADER SECTION
  Widget _buildHeader(BuildContext context, [String avatarPath = 'assets/images/pfp-female.png']) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "This Month",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getSecondaryText(context),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                "Overview",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getPrimaryText(context),
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 16.w),
        CircleAvatar(
          backgroundImage: AssetImage(avatarPath),
          radius: 24.r,
        ),
      ],
    );
  }

  // 2️⃣ BALANCE CARD (Hero Section)
  Widget _buildBalanceCard(
    BuildContext context,
    int balanceKobo,
    int incomeKobo,
    int expensesKobo,
  ) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Net Balance",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.getSecondaryText(context),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            _formatCurrency(balanceKobo),
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 32.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.getPrimaryText(context),
            ),
          ),
          SizedBox(height: 24.h),
          Row(
            children: [
              _buildBalanceSummary(
                context,
                "Income",
                _formatCurrency(incomeKobo),
                true,
              ),
              SizedBox(width: 32.w),
              _buildBalanceSummary(
                context,
                "Expenses",
                _formatCurrency(expensesKobo),
                false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceSummary(
    BuildContext context,
    String label,
    String amount,
    bool isIncome,
  ) {
    final iconColor = isIncome
        ? AppColors.getPositive(context)
        : AppColors.getNegative(context);

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.06),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isIncome
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 14.sp,
            color: iconColor.withOpacity(0.8),
          ),
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.sp,
                color: AppColors.getSecondaryText(context),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              amount,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.getPrimaryText(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 3️⃣ SPENDING OVERVIEW
  Widget _buildSpendingOverview(
    BuildContext context,
    List<MapEntry<TransactionCategory, int>> top3Spends,
    int totalExpensesKobo,
  ) {
    final hasExpenses = totalExpensesKobo > 0 && top3Spends.isNotEmpty;

    final List<double> chartValues = hasExpenses
        ? top3Spends.map((e) => e.value.toDouble()).toList()
        : [1.0];

    final List<Color> chartColors = hasExpenses
        ? [
            AppColors.getPrimaryText(context),
            AppColors.getSecondaryText(context),
            AppColors.getDivider(context),
          ].sublist(0, math.min(top3Spends.length, 3))
        : [AppColors.getDivider(context).withOpacity(0.3)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Spending Overview",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.getPrimaryText(context),
                letterSpacing: -0.3,
              ),
            ),
            Text(
              "This Month",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.sp,
                color: AppColors.getSecondaryText(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: AppColors.getSurface(context),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.getDivider(context)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 90.w,
                    height: 90.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size(90.w, 90.w),
                          painter: DonutChartPainter(
                            values: chartValues,
                            colors: chartColors,
                            strokeWidth: 12.w,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 32.w),
                  Expanded(
                    child: Column(
                      children: hasExpenses
                          ? top3Spends.map((entry) {
                              final index = top3Spends.indexOf(entry);
                              final percent =
                                  (entry.value / totalExpensesKobo * 100)
                                      .toStringAsFixed(0);
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == top3Spends.length - 1
                                      ? 0
                                      : 20.h,
                                ),
                                child: _buildCategoryRow(
                                  context,
                                  "${entry.key.label} ($percent%)",
                                  _formatCurrency(entry.value),
                                  chartColors[index],
                                ),
                              );
                            }).toList()
                          : [
                              _buildCategoryRow(
                                context,
                                "No expenses yet",
                                "₦0",
                                AppColors.getDivider(context),
                              ),
                            ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.getBackground(context),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.insights_rounded,
                      size: 16.sp,
                      color: AppColors.getSecondaryText(context),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        hasExpenses
                            ? "Highest spending: ${top3Spends.first.key.label}"
                            : "Start logging expenses to see highlights",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.sp,
                          color: AppColors.getSecondaryText(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryRow(
    BuildContext context,
    String title,
    String amount,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.sp,
              color: AppColors.getPrimaryText(context),
            ),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 13.sp,
            color: AppColors.getSecondaryText(context),
          ),
        ),
      ],
    );
  }

  // 4️⃣ INSIGHTS PREVIEW
  Widget _buildInsights(BuildContext context, List<InsightModel> insights) {
    final List<Widget> insightCards = [];

    if (insights.isNotEmpty) {
      for (final insight in insights) {
        IconData icon = Icons.insights_rounded;
        Color semanticColor = AppColors.getPrimaryText(context);

        switch (insight.type) {
          case InsightType.aboveAverage:
            icon = Icons.trending_up_rounded;
            semanticColor = AppColors.getWarning(context);
            break;
          case InsightType.withinRange:
            icon = Icons.check_circle_outline_rounded;
            semanticColor = AppColors.getPositive(context);
            break;
          case InsightType.efficient:
            icon = Icons.trending_down_rounded;
            semanticColor = AppColors.getPositive(context);
            break;
          case InsightType.warning:
            icon = Icons.warning_amber_rounded;
            semanticColor = AppColors.getNegative(context);
            break;
        }

        insightCards.add(
          _buildInsightCard(
            context,
            insight.description.isNotEmpty
                ? insight.description
                : insight.title,
            icon,
            semanticColor,
          ),
        );
      }
    } else {
      // Dynamic empty state fallback cards
      insightCards.addAll([
        _buildInsightCard(
          context,
          "No spending insights generated yet. We'll update this as you log transactions.",
          Icons.insights_rounded,
          AppColors.getSecondaryText(context),
        ),
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "Insights",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.getPrimaryText(context),
                letterSpacing: -0.3,
              ),
            ),
            Text(
              "Based on your spending",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.sp,
                color: AppColors.getSecondaryText(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: insightCards
                .map(
                  (card) => Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: card,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightCard(
    BuildContext context,
    String text,
    IconData icon,
    Color semanticColor,
  ) {
    return Container(
      width: 220.w,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: AppColors.getDivider(context).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  icon,
                  size: 16.sp,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  color: semanticColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            text,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.sp,
              height: 1.4,
              color: AppColors.getPrimaryText(context),
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // 5️⃣ QUICK ACTIONS
  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            context,
            "Add Expense",
            Icons.arrow_downward_rounded,
            onTap: () => _showAddBottomSheet(context, false),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: _buildActionButton(
            context,
            "Add Income",
            Icons.arrow_upward_rounded,
            onTap: () => _showAddBottomSheet(context, true),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String title,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(100.r),
          border: Border.all(color: AppColors.getDivider(context)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.sp, color: AppColors.getSecondaryText(context)),
            SizedBox(width: 6.w),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.getPrimaryText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Skeleton Loader structures
  Widget _buildLoadingState(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              SizedBox(height: 32.h),
              _buildSkeletonCard(context, height: 180.h),
              SizedBox(height: 32.h),
              _buildSkeletonCard(context, height: 240.h),
              SizedBox(height: 32.h),
              _buildSkeletonCard(context, height: 120.h),
              SizedBox(height: 32.h),
              _buildQuickActions(context),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonCard(BuildContext context, {required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Center(
        child: SizedBox(width: 36.w, height: 24.w, child: PeerPayLoader(height: 24, barWidth: 3)),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.getNegative(context),
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Something went wrong",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getPrimaryText(context),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  error,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.sp,
                    color: AppColors.getSecondaryText(context),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Minimal Custom Painter for the Donut Chart Overview
class DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double strokeWidth;

  DonutChartPainter({
    required this.values,
    required this.colors,
    this.strokeWidth = 16,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double total = values.fold(0, (sum, item) => sum + item);
    if (total == 0) return;

    double startAngle = -math.pi / 2;

    final trackPaint = Paint()
      ..color = colors.last.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final gap = 0.08;
      canvas.drawArc(
        rect,
        startAngle + (gap / 2),
        sweepAngle - gap,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
