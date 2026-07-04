import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/core/widgets/buttons.dart';
import 'package:peerpay/app/core/widgets/custom_text_field.dart';
import 'package:peerpay/app/data/models/firebase/transaction_model.dart';
import 'package:peerpay/app/data/services/transaction_service.dart';
import 'package:peerpay/app/theme/colors.dart';

enum _EditStep { amount, details }

class EditTransactionBottomSheet extends ConsumerStatefulWidget {
  final TransactionModel transaction;

  const EditTransactionBottomSheet({super.key, required this.transaction});

  @override
  ConsumerState<EditTransactionBottomSheet> createState() =>
      _EditTransactionBottomSheetState();
}

class _EditTransactionBottomSheetState
    extends ConsumerState<EditTransactionBottomSheet> {
  late TextEditingController _noteController;
  late TransactionCategory? _selectedCategory;
  late String _selectedDate;
  late DateTime _selectedDateTime;
  late String _amountString;
  _EditStep _currentStep = _EditStep.amount;

  @override
  void initState() {
    super.initState();
    final naira = widget.transaction.amountNaira;
    if (naira == naira.toInt()) {
      _amountString = naira.toInt().toString();
    } else {
      _amountString = naira.toStringAsFixed(2);
    }

    _noteController = TextEditingController(text: widget.transaction.note);
    _selectedCategory = widget.transaction.category;
    _selectedDateTime = widget.transaction.transactionDate;

    // Format initial date for display
    final date = widget.transaction.transactionDate;
    final isToday =
        date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;
    if (isToday) {
      _selectedDate = "Today";
    } else {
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
      _selectedDate =
          "${monthStr} ${date.day}, $formattedHour:$formattedMinute $period";
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _deleteTransaction() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await ref
          .read(transactionServiceProvider)
          .softDeleteTransaction(
            userId: uid,
            transactionId: widget.transaction.id,
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Transaction deleted successfully",
              style: TextStyle(fontFamily: 'Inter'),
            ),
            backgroundColor: AppColors.getNegative(context),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20.w),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Failed to delete transaction: $e",
              style: const TextStyle(fontFamily: 'Inter'),
            ),
            backgroundColor: AppColors.getNegative(context),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20.w),
          ),
        );
      }
    }
  }

  void _onKeyTap(String val) {
    setState(() {
      if (val == '⌫') {
        if (_amountString.isNotEmpty) {
          _amountString = _amountString.substring(0, _amountString.length - 1);
          if (_amountString.isEmpty) {
            _amountString = '0';
          }
        }
      } else if (val == '.') {
        if (!_amountString.contains('.')) {
          _amountString = '$_amountString.';
        }
      } else {
        if (_amountString == '0') {
          _amountString = val;
        } else {
          // Check decimal places to avoid more than 2 decimal digits
          if (_amountString.contains('.')) {
            final parts = _amountString.split('.');
            if (parts[1].length < 2) {
              _amountString = '$_amountString$val';
            }
          } else {
            // Limit to max 9 digits
            if (_amountString.length < 9) {
              _amountString = '$_amountString$val';
            }
          }
        }
      }
    });
  }

  Future<void> _selectDate() async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (theme.platform == TargetPlatform.iOS) {
      DateTime tempDateTime = _selectedDateTime;

      await showCupertinoModalPopup<void>(
        context: context,
        builder: (BuildContext context) {
          return Container(
            height: 320.h,
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Container(
                    height: 50.h,
                    color: isDark
                        ? const Color(0xFF2C2C2C)
                        : const Color(0xFFF5F5F7),
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15.sp,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          child: Text(
                            'Done',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _selectedDateTime = tempDateTime;
                              _updateFormattedDate(tempDateTime);
                            });
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CupertinoTheme(
                      data: CupertinoThemeData(
                        brightness: isDark ? Brightness.dark : Brightness.light,
                        textTheme: CupertinoTextThemeData(
                          dateTimePickerTextStyle: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 18.sp,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                      child: CupertinoDatePicker(
                        initialDateTime: _selectedDateTime,
                        mode: CupertinoDatePickerMode.dateAndTime,
                        use24hFormat: false,
                        onDateTimeChanged: (DateTime newDateTime) {
                          tempDateTime = newDateTime;
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: _selectedDateTime,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        builder: (context, child) {
          return Theme(
            data: theme.copyWith(
              colorScheme: isDark
                  ? ColorScheme.dark(
                      primary: AppColors.getPrimaryText(context),
                      onPrimary: AppColors.getBackground(context),
                      surface: AppColors.getSurface(context),
                      onSurface: AppColors.getPrimaryText(context),
                    )
                  : ColorScheme.light(
                      primary: AppColors.getPrimaryText(context),
                      onPrimary: AppColors.getBackground(context),
                      surface: AppColors.getSurface(context),
                      onSurface: AppColors.getPrimaryText(context),
                    ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.getPrimaryText(context),
                ),
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedDate != null && mounted) {
        final TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
          builder: (context, child) {
            return Theme(
              data: theme.copyWith(
                colorScheme: isDark
                    ? ColorScheme.dark(
                        primary: AppColors.getPrimaryText(context),
                        onPrimary: AppColors.getBackground(context),
                        surface: AppColors.getSurface(context),
                        onSurface: AppColors.getPrimaryText(context),
                      )
                    : ColorScheme.light(
                        primary: AppColors.getPrimaryText(context),
                        onPrimary: AppColors.getBackground(context),
                        surface: AppColors.getSurface(context),
                        onSurface: AppColors.getPrimaryText(context),
                      ),
              ),
              child: child!,
            );
          },
        );

        if (pickedTime != null) {
          final newDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          setState(() {
            _selectedDateTime = newDateTime;
            _updateFormattedDate(newDateTime);
          });
        }
      }
    }
  }

  void _updateFormattedDate(DateTime date) {
    final isToday =
        date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;
    if (isToday) {
      _selectedDate = "Today";
    } else {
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
      _selectedDate =
          "${monthStr} ${date.day}, $formattedHour:$formattedMinute $period";
    }
  }

  @override
  Widget build(BuildContext context) {
    // Format display amount with commas (e.g. 3500 -> 3,500)
    String formattedAmount = _amountString;
    try {
      final parts = _amountString.split('.');
      final wholePart = parts[0];
      final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
      final wholeFormatted = wholePart.replaceAllMapped(
        reg,
        (Match match) => '${match[1]},',
      );
      formattedAmount = parts.length > 1
          ? '$wholeFormatted.${parts[1]}'
          : wholeFormatted;
    } catch (_) {}

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.78,
        decoration: BoxDecoration(
          color: AppColors.getBackground(context),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
          border: Border.all(color: AppColors.getDivider(context)),
        ),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: _currentStep == _EditStep.amount
              ? _buildAmountStep(context, formattedAmount)
              : _buildDetailsStep(context, formattedAmount),
        ),
      ),
    );
  }

  // ===========================================================================
  // STEP 1: AMOUNT ENTRY
  // ===========================================================================
  Widget _buildAmountStep(BuildContext context, String formattedAmount) {
    return Column(
      key: const ValueKey('amount_step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pull Bar Indicator
        Center(
          child: Container(
            width: 36.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.getDivider(context),
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
        ),
        SizedBox(height: 16.h),

        // Header (Simple)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Edit Amount",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.getPrimaryText(context),
                letterSpacing: -0.5,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: widget.transaction.type == TransactionType.income
                    ? AppColors.getPositive(context).withOpacity(0.06)
                    : AppColors.getNegative(context).withOpacity(0.06),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Text(
                widget.transaction.type == TransactionType.income
                    ? "Income"
                    : "Expense",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: widget.transaction.type == TransactionType.income
                      ? AppColors.getPositive(context).withOpacity(0.8)
                      : AppColors.getNegative(context).withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),

        const Spacer(),

        // Large Amount Display
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "₦",
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                formattedAmount,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 42.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getPrimaryText(context),
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Custom Keypad
        _buildKeypad(context),

        SizedBox(height: 24.h),

        // Continue Button
        Button(
          border: false,
          text: "Continue",
          onTap: () {
            setState(() {
              _currentStep = _EditStep.details;
            });
          },
        ),
        SizedBox(height: 8.h),
        Center(
          child: TextButton(
            onPressed: _deleteTransaction,
            child: Text(
              "Delete Transaction",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.getNegative(context).withOpacity(0.8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // STEP 2: CATEGORY & METADATA DETAILS
  // ===========================================================================
  Widget _buildDetailsStep(BuildContext context, String formattedAmount) {
    return Column(
      key: const ValueKey('details_step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pull Bar Indicator
        Center(
          child: Container(
            width: 36.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.getDivider(context),
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
        ),
        SizedBox(height: 16.h),

        // Header with Back Arrow
        Row(
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _currentStep = _EditStep.amount;
                });
              },
              child: Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.getDivider(context)),
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 16.sp,
                  color: AppColors.getPrimaryText(context),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              "Add Details",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.getPrimaryText(context),
                letterSpacing: -0.5,
              ),
            ),
            const Spacer(),
            // Non-editable mini amount preview
            Text(
              "₦$formattedAmount",
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.getPrimaryText(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 24.h),
        // Step 2 Form Content
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.transaction.type != TransactionType.income) ...[
                  // Category Label
                  Text(
                    "Category",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getSecondaryText(context),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Category Chips
                  SizedBox(
                    height: 44.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: TransactionCategory.values.length,
                      itemBuilder: (context, index) {
                        final cat = TransactionCategory.values[index];
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCategory = cat;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.getPrimaryText(context)
                                    : AppColors.getSurface(context),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.transparent
                                      : AppColors.getDivider(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    cat.icon,
                                    size: 16.sp,
                                    color: isSelected
                                        ? AppColors.getBackground(context)
                                        : AppColors.getPrimaryText(context),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    cat.label,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.getBackground(context)
                                          : AppColors.getPrimaryText(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 24.h),
                ],

                // Date Picker Row
                GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 14.h,
                      horizontal: 16.w,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.getDivider(context)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Date & Time",
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.getPrimaryText(context),
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              _selectedDate,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13.sp,
                                color: AppColors.getSecondaryText(context),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16.sp,
                              color: AppColors.getSecondaryText(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Note Field
                Text(
                  "Note",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.getSecondaryText(context),
                  ),
                ),
                SizedBox(height: 12.h),
                CustomTextField(
                  controller: _noteController,
                  hintText: "Add a note",
                  fontSize: 14.sp,
                  paddingHeight: 12.h,
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),

        // Action Buttons
        Padding(
          padding: EdgeInsets.only(top: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Button(
                border: false,
                text: "Save Changes",
                disabled:
                    widget.transaction.type != TransactionType.income &&
                    _selectedCategory == null,
                onTap: () async {
                  final uid = FirebaseAuth.instance.currentUser?.uid;
                  if (uid == null) return;

                  final amountDouble = double.tryParse(_amountString) ?? 0.0;
                  final amountKobo = (amountDouble * 100).round();

                  try {
                    await ref
                        .read(transactionServiceProvider)
                        .updateTransaction(
                          userId: uid,
                          transactionId: widget.transaction.id,
                          type: widget.transaction.type,
                          category:
                              widget.transaction.type == TransactionType.income
                              ? null
                              : _selectedCategory,
                          amountKobo: amountKobo,
                          note: _noteController.text.trim().isEmpty
                              ? null
                              : _noteController.text.trim(),
                          transactionDate: _selectedDateTime,
                        );

                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            "Transaction updated successfully",
                            style: TextStyle(fontFamily: 'Inter'),
                          ),
                          backgroundColor: AppColors.getPrimaryText(context),
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.all(20.w),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Failed to update transaction: $e",
                            style: const TextStyle(fontFamily: 'Inter'),
                          ),
                          backgroundColor: AppColors.getNegative(context),
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.all(20.w),
                        ),
                      );
                    }
                  }
                },
              ),
              SizedBox(height: 8.h),
              Center(
                child: TextButton(
                  onPressed: _deleteTransaction,
                  child: Text(
                    "Delete Transaction",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getNegative(context).withOpacity(0.8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // KEYPAD BUILDER
  // ===========================================================================
  Widget _buildKeypad(BuildContext context) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '⌫'],
    ];

    return Column(
      children: keys.map((row) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              return _buildKeypadButton(context, key);
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKeypadButton(BuildContext context, String key) {
    final isBackspace = key == '⌫';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          _onKeyTap(key);
        },
        borderRadius: BorderRadius.circular(36.r),
        splashColor: AppColors.getPrimaryText(context).withOpacity(0.08),
        highlightColor: AppColors.getPrimaryText(context).withOpacity(0.04),
        child: Container(
          width: 72.w,
          height: 72.w,
          decoration: BoxDecoration(
            color: AppColors.getDivider(context).withOpacity(0.04),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: isBackspace
              ? Icon(
                  Icons.backspace_outlined,
                  size: 20.sp,
                  color: AppColors.getPrimaryText(context),
                )
              : Text(
                  key,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.getPrimaryText(context),
                  ),
                ),
        ),
      ),
    );
  }
}
