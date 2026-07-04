import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peerpay/app/core/widgets/buttons.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/features/add/widgets/add_transaction_bottom_sheet.dart';
import 'package:peerpay/app/theme/colors.dart';
import 'package:peerpay/app/data/models/firebase/peer_benchmark_model.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/services/benchmark_service.dart';
import 'package:peerpay/app/data/services/transaction_service.dart';
import 'package:peerpay/app/data/services/user_service.dart';

class BenchmarksScreen extends ConsumerStatefulWidget {
  const BenchmarksScreen({super.key});

  @override
  ConsumerState<BenchmarksScreen> createState() => _BenchmarksScreenState();
}

class _BenchmarksScreenState extends ConsumerState<BenchmarksScreen> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserStreamProvider);
    final benchmarkAsync = ref.watch(currentUserBenchmarkStreamProvider);
    final transactionsAsync = ref.watch(userTransactionsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user == null) {
              return Center(
                child: Text(
                  "Please sign in or complete profile setup",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16.sp,
                    color: AppColors.getSecondaryText(context),
                  ),
                ),
              );
            }

            return benchmarkAsync.when(
              data: (benchmark) {
                if (benchmark == null || !benchmark.eligibleForBenchmarking) {
                  return _buildEmptyState(context);
                }

                return transactionsAsync.when(
                  data: (transactions) {
                    return _buildPopulatedState(
                      context,
                      user,
                      benchmark,
                      transactions,
                    );
                  },
                  loading: () => Center(child: PeerPayLoader()),
                  error: (err, stack) => Center(
                    child: Text(
                      "Error loading transactions: $err",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: AppColors.getNegative(context),
                      ),
                    ),
                  ),
                );
              },
              loading: () => Center(child: PeerPayLoader()),
              error: (err, stack) => Center(
                child: Text(
                  "Error loading benchmarks: $err",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.getNegative(context),
                  ),
                ),
              ),
            );
          },
          loading: () => Center(child: PeerPayLoader()),
          error: (err, stack) => Center(
            child: Text(
              "Error loading user profile: $err",
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.getNegative(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // EMPTY STATE
  // ===========================================================================
  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              color: AppColors.getDivider(context).withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.analytics_outlined,
              size: 32.sp,
              color: AppColors.getSecondaryText(context),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            "We’re still building your peer insights",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.getPrimaryText(context),
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            "Your peer group needs more activity before benchmarks become available.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.sp,
              color: AppColors.getSecondaryText(context),
              height: 1.5,
            ),
          ),
          SizedBox(height: 32.h),
          Button(
            border: false,
            text: "Add Transaction",
            onTap: () => _showAddBottomSheet(context, true),
          ),
        ],
      ),
    );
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

  // ===========================================================================
  // POPULATED STATE
  // ===========================================================================
  Widget _buildPopulatedState(
    BuildContext context,
    UserModel user,
    PeerBenchmarkModel benchmark,
    List<TransactionModel> transactions,
  ) {
    final now = DateTime.now();
    // Filter only expenses for current month and year
    final currentMonthExpenses = transactions
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              t.category != null &&
              t.transactionDate.month == now.month &&
              t.transactionDate.year == now.year,
        )
        .toList();

    // Group expenses by category
    final Map<TransactionCategory, int> userCategoryTotalsKobo = {};
    for (final category in TransactionCategory.values) {
      userCategoryTotalsKobo[category] = 0;
    }
    for (final t in currentMonthExpenses) {
      if (t.category != null) {
        userCategoryTotalsKobo[t.category!] =
            (userCategoryTotalsKobo[t.category!] ?? 0) + t.amountKobo;
      }
    }

    // Determine which categories to show.
    // Display categories that have non-zero user spending or non-zero peer averages.
    var activeCategories = TransactionCategory.values.where((category) {
      final peerAverage = benchmark.categoryAveragesKobo[category] ?? 0;
      final userSpend = userCategoryTotalsKobo[category] ?? 0;
      return peerAverage > 0 || userSpend > 0;
    }).toList();

    // Fallback if no categories are active, show default categories
    if (activeCategories.isEmpty) {
      activeCategories = [
        TransactionCategory.food,
        TransactionCategory.transport,
        TransactionCategory.data,
      ];
    }

    // Calculate metrics
    int aboveAverageCount = 0;
    int totalUserSpendKobo = 0;
    int totalPeerAverageKobo = 0;

    for (final category in activeCategories) {
      final userSpend = userCategoryTotalsKobo[category] ?? 0;
      final peerAverage = benchmark.categoryAveragesKobo[category] ?? 0;

      totalUserSpendKobo += userSpend;
      totalPeerAverageKobo += peerAverage;

      if (userSpend > peerAverage) {
        aboveAverageCount++;
      }
    }

    // Cohort Display text (from user metadata)
    final cohortLabel = [
      user.yearOfStudy?.label,
      user.faculty?.slug.toUpperCase(),
      user.incomeRange?.label,
    ].whereType<String>().join(' • ');

    // Generate Insights dynamically
    final insights = <String>[];
    for (final category in activeCategories) {
      final userSpend = userCategoryTotalsKobo[category] ?? 0;
      final peerAverage = benchmark.categoryAveragesKobo[category] ?? 0;

      if (peerAverage > 0) {
        final diffPercent = ((userSpend - peerAverage) / peerAverage) * 100;
        if (diffPercent > 20) {
          insights.add(
            "You spend more on ${category.label.toLowerCase()} than most students in your peer group.",
          );
        } else if (diffPercent < -20 && userSpend > 0) {
          insights.add(
            "Your ${category.label.toLowerCase()} spending is highly efficient compared to your peers.",
          );
        }
      }
    }

    if (insights.isEmpty) {
      insights.add(
        "Your spending is well-aligned with your peers. Keep tracking to see future trends!",
      );
    }

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildHeader(context),
        SizedBox(height: 24.h),
        _buildPeerGroupContext(context, cohortLabel),
        SizedBox(height: 20.h),
        _buildOverallSummary(
          context,
          aboveAverageCount,
          totalUserSpendKobo > totalPeerAverageKobo,
        ),

        SizedBox(height: 32.h),
        _buildSectionTitle(context, "Category Breakdown"),
        SizedBox(height: 16.h),
        ...activeCategories.map((category) {
          final userSpendKobo = userCategoryTotalsKobo[category] ?? 0;
          final peerAverageKobo = benchmark.categoryAveragesKobo[category] ?? 0;

          // Convert to double (Naira) for display/calculations
          final youNaira = userSpendKobo / 100.0;
          final peersNaira = peerAverageKobo / 100.0;

          // Calculate percentage diff
          String percentageStr = "0%";
          String status = "Within range";

          if (peerAverageKobo > 0) {
            final diffPercent =
                ((userSpendKobo - peerAverageKobo) / peerAverageKobo) * 100;
            final roundedDiff = diffPercent.round();
            if (roundedDiff > 0) {
              percentageStr = "+$roundedDiff%";
            } else if (roundedDiff < 0) {
              percentageStr = "$roundedDiff%";
            } else {
              percentageStr = "0%";
            }

            if (diffPercent > 10) {
              status = "Above average";
            } else if (diffPercent < -10) {
              status = "Efficient spending";
            } else {
              status = "Within range";
            }
          } else if (userSpendKobo > 0) {
            percentageStr = "+100%";
            status = "Above average";
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _buildCategoryCard(
              context,
              category.label,
              category.icon,
              youNaira.round(),
              peersNaira.round(),
              percentageStr,
              status,
            ),
          );
        }).toList(),

        SizedBox(height: 32.h),
        _buildSectionTitle(context, "Key Insights"),
        SizedBox(height: 16.h),
        ...insights
            .map(
              (insight) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildInsightCard(context, insight),
              ),
            )
            .toList(),

        SizedBox(height: 40.h),
      ],
    );
  }

  // ===========================================================================
  // SECTION COMPONENTS
  // ===========================================================================

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.getPrimaryText(context),
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Benchmarks",
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.getPrimaryText(context),
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          "Compare your spending with similar students",
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.sp,
            color: AppColors.getSecondaryText(context),
          ),
        ),
      ],
    );
  }

  Widget _buildPeerGroupContext(BuildContext context, String cohortLabel) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 18.sp,
            color: AppColors.getSecondaryText(context),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              cohortLabel.isEmpty ? "Your Peer Group" : cohortLabel,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.getSecondaryText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallSummary(
    BuildContext context,
    int aboveAverageCount,
    bool isAboveAverageOverall,
  ) {
    String title;
    if (aboveAverageCount == 0) {
      title = "You spend within or below peer averages in all categories";
    } else if (aboveAverageCount == 1) {
      title = "You spend more than your peers in 1 category";
    } else {
      title = "You spend more than your peers in $aboveAverageCount categories";
    }

    String subtitle = isAboveAverageOverall
        ? "Your overall spending is above the group average this month."
        : "Your overall spending is below the group average this month. Great job!";

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.getDivider(context).withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.analytics_outlined,
              size: 20.sp,
              color: AppColors.getPrimaryText(context),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getPrimaryText(context),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.sp,
                    color: AppColors.getSecondaryText(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    String title,
    IconData icon,
    int you,
    int peers,
    String percentage,
    String status,
  ) {
    // Determine tiny semantic accent color
    Color statusColor;
    if (status == "Above average") {
      statusColor = AppColors.getNegative(context);
    } else if (status == "Efficient spending") {
      statusColor = AppColors.getPositive(context);
    } else {
      statusColor = AppColors.getSecondaryText(context);
    }

    // Comma formatter helper
    String formatNum(int val) {
      return val.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Category
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.getDivider(context).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  icon,
                  size: 16.sp,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),

          // Middle: You vs Peers Comparison
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "You",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.sp,
                      color: AppColors.getSecondaryText(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "₦${formatNum(you)}",
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getPrimaryText(context),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Peers",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.sp,
                      color: AppColors.getSecondaryText(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "₦${formatNum(peers)}",
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getSecondaryText(context),
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 16.h),
          Divider(
            color: AppColors.getDivider(context).withOpacity(0.5),
            height: 1,
          ),
          SizedBox(height: 16.h),

          // Bottom: Difference + Status Label
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  percentage,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: statusColor.withOpacity(0.9),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                status,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getSecondaryText(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.getDivider(context).withOpacity(0.03),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              size: 16.sp,
              color: AppColors.getSecondaryText(context),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.sp,
                height: 1.4,
                color: AppColors.getPrimaryText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
