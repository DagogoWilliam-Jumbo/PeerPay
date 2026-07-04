import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:peerpay/app/core/widgets/custom_text_field.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';
import 'package:peerpay/app/data/services/transaction_service.dart';
import 'package:peerpay/app/features/transactions/widgets/edit_transaction_bottom_sheet.dart';
import 'package:peerpay/app/theme/colors.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  final List<String> _filters = [
    'All',
    'Income',
    'Expense',
    'Food',
    'Transport',
    'Data',
    'Housing',
    'Social',
    'Groceries',
    'Entertainment',
    'Work',
    'Miscellaneous',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            _buildSearchAndFilters(context),
            Expanded(child: _buildTransactionList(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Text(
        "Transactions",
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 24.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.getPrimaryText(context),
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: CustomTextField(
            controller: _searchController,
            hintText: "Search transactions",
            fontSize: 14.sp,
            paddingHeight: 12.h,
            onChanged: (val) {
              setState(() {});
            },
            prefix: Padding(
              padding: EdgeInsets.all(12.0),
              child: SvgPicture.asset(
                'assets/icons/search-normal.svg',
                width: 20.w,
                height: 20.h,
              ),
            ),
          ),
        ),
        SizedBox(height: 16.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            children: _filters.map((filter) {
              final isSelected = _selectedFilter == filter;
              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.getPrimaryText(context)
                          : AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(100.r),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.getDivider(context),
                      ),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? AppColors.getBackground(context)
                            : AppColors.getPrimaryText(context),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: 8.h),
        Divider(color: AppColors.getDivider(context), height: 1),
      ],
    );
  }

  Widget _buildTransactionList(BuildContext context) {
    final transactionsAsync = ref.watch(userTransactionsStreamProvider);

    return transactionsAsync.when(
      data: (transactions) {
        final query = _searchController.text.trim().toLowerCase();
        var filteredList = transactions;

        if (query.isNotEmpty) {
          filteredList = filteredList.where((tx) {
            final noteMatch = tx.note?.toLowerCase().contains(query) ?? false;
            final categoryMatch =
                tx.category?.label.toLowerCase().contains(query) ?? false;
            return noteMatch || categoryMatch;
          }).toList();
        }

        if (_selectedFilter != 'All') {
          if (_selectedFilter == 'Income') {
            filteredList = filteredList
                .where((tx) => tx.type == TransactionType.income)
                .toList();
          } else if (_selectedFilter == 'Expense') {
            filteredList = filteredList
                .where((tx) => tx.type == TransactionType.expense)
                .toList();
          } else {
            filteredList = filteredList
                .where((tx) => tx.category?.label == _selectedFilter)
                .toList();
          }
        }

        if (filteredList.isEmpty) {
          return Center(
            child: Text(
              "No transactions found",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.sp,
                color: AppColors.getSecondaryText(context),
              ),
            ),
          );
        }

        return _buildGroupedListView(context, filteredList);
      },
      loading: () => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PeerPayLoader(),
            SizedBox(height: 10),
            Text(
              "Loading transactions...",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.sp,
                color: AppColors.getSecondaryText(context),
              ),
            ),
          ],
        ),
      ),
      error: (error, stack) {
        print(error);
        return Center(
          child: Text(
            "Error: $error",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.sp,
              color: AppColors.getNegative(context),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupedListView(
    BuildContext context,
    List<TransactionModel> transactions,
  ) {
    final Map<String, List<TransactionModel>> groups = {};
    final now = DateTime.now();

    for (final tx in transactions) {
      final date = tx.transactionDate;
      String groupLabel;

      if (date.year == now.year &&
          date.month == now.month &&
          date.day == now.day) {
        groupLabel = "Today";
      } else {
        final yesterday = now.subtract(const Duration(days: 1));
        if (date.year == yesterday.year &&
            date.month == yesterday.month &&
            date.day == yesterday.day) {
          groupLabel = "Yesterday";
        } else {
          final difference = now.difference(date).inDays;
          if (difference < 7) {
            groupLabel = "This Week";
          } else {
            groupLabel = "Earlier";
          }
        }
      }

      groups.putIfAbsent(groupLabel, () => []).add(tx);
    }

    final List<Widget> listItems = [];
    final orderedKeys = ["Today", "Yesterday", "This Week", "Earlier"];

    for (final key in orderedKeys) {
      if (groups.containsKey(key)) {
        listItems.add(_buildGroupLabel(context, key));
        for (final tx in groups[key]!) {
          listItems.add(_buildTransactionRow(context, tx));
        }
        listItems.add(SizedBox(height: 16.h));
      }
    }

    for (final key in groups.keys) {
      if (!orderedKeys.contains(key)) {
        listItems.add(_buildGroupLabel(context, key));
        for (final tx in groups[key]!) {
          listItems.add(_buildTransactionRow(context, tx));
        }
        listItems.add(SizedBox(height: 16.h));
      }
    }

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      children: listItems,
    );
  }

  Widget _buildGroupLabel(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, top: 8.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.getSecondaryText(context),
        ),
      ),
    );
  }

  Widget _buildTransactionRow(BuildContext context, TransactionModel tx) {
    final isIncome = tx.type == TransactionType.income;
    final icon = isIncome
        ? Icons.arrow_downward_rounded
        : (tx.category?.icon ?? Icons.help_outline);
    final title = isIncome ? "Income" : (tx.category?.label ?? "Expense");

    final date = tx.transactionDate;
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final monthStr = months[date.month - 1];
    final formattedHour = date.hour > 12
        ? date.hour - 12
        : (date.hour == 0 ? 12 : date.hour);
    final formattedMinute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    final dateString =
        "${monthStr} ${date.day}, $formattedHour:$formattedMinute $period";

    final amountDouble = tx.amountNaira;
    String amountString = "";
    try {
      final parts = amountDouble.toStringAsFixed(2).split('.');
      final wholePart = parts[0];
      final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
      final wholeFormatted = wholePart.replaceAllMapped(
        reg,
        (Match match) => '${match[1]},',
      );
      amountString = parts[1] == '00'
          ? wholeFormatted
          : '$wholeFormatted.${parts[1]}';
    } catch (_) {
      amountString = amountDouble.toString();
    }

    final displayAmount = "${isIncome ? '+' : '-'}₦$amountString";

    return Dismissible(
      key: ValueKey(tx.id),
      background: _buildSwipeBackground(context, true),
      secondaryBackground: _buildSwipeBackground(context, false),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _showEditBottomSheet(context, tx);
          return false;
        } else {
          final uid = FirebaseAuth.instance.currentUser?.uid;
          if (uid == null) return false;

          try {
            await ref
                .read(transactionServiceProvider)
                .softDeleteTransaction(userId: uid, transactionId: tx.id);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "$title transaction deleted",
                    style: const TextStyle(fontFamily: 'Inter'),
                  ),
                  backgroundColor: AppColors.getNegative(context),
                  behavior: SnackBarBehavior.floating,
                  margin: EdgeInsets.all(20.w),
                ),
              );
            }
            return true;
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Failed to delete transaction: $e"),
                  backgroundColor: AppColors.getNegative(context),
                ),
              );
            }
            return false;
          }
        }
      },
      child: GestureDetector(
        onTap: () {
          _showEditBottomSheet(context, tx);
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.getDivider(context).withOpacity(0.5),
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: AppColors.getDivider(context)),
                ),
                child: Icon(
                  icon,
                  size: 18.sp,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.note != null && tx.note!.isNotEmpty ? tx.note! : title,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getPrimaryText(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      dateString,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.sp,
                        color: AppColors.getSecondaryText(context),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    isIncome
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: 12.sp,
                    color: isIncome
                        ? AppColors.getPositive(context).withOpacity(0.8)
                        : AppColors.getSecondaryText(context).withOpacity(0.4),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    displayAmount,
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
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeBackground(BuildContext context, bool isEdit) {
    final color = isEdit
        ? AppColors.getInfo(context)
        : AppColors.getNegative(context);
    final icon = isEdit ? Icons.edit_rounded : Icons.delete_outline_rounded;
    final alignment = isEdit ? Alignment.centerLeft : Alignment.centerRight;

    return Container(
      color: color.withOpacity(0.1),
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Icon(icon, color: color.withOpacity(0.8), size: 20.sp),
    );
  }

  void _showEditBottomSheet(BuildContext context, TransactionModel tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return EditTransactionBottomSheet(transaction: tx);
      },
    );
  }
}
