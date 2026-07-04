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

enum _AddStep { amount, details }

class AddTransactionBottomSheet extends ConsumerStatefulWidget {
  final bool initialIsIncome;

  const AddTransactionBottomSheet({
    super.key,
    this.initialIsIncome = false,
  });

  @override
  ConsumerState<AddTransactionBottomSheet> createState() => _AddTransactionBottomSheetState();
}

class _AddTransactionBottomSheetState extends ConsumerState<AddTransactionBottomSheet> {
  late TextEditingController _noteController;
  late String _amountString;
  _AddStep _currentStep = _AddStep.amount;
  late bool _isIncome;

  TransactionCategory? _selectedCategory;
  String _selectedDate = "Today";
  DateTime _selectedDateTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _isIncome = widget.initialIsIncome;
    _amountString = '0';
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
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
                    color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F7),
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
    final isToday = date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;
    if (isToday) {
      _selectedDate = "Today";
    } else {
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final monthStr = months[date.month - 1];
      final formattedHour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
      final formattedMinute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';
      _selectedDate = "${monthStr} ${date.day}, $formattedHour:$formattedMinute $period";
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedAmount = _amountString;
    try {
      final parts = _amountString.split('.');
      final wholePart = parts[0];
      final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
      final wholeFormatted = wholePart.replaceAllMapped(reg, (Match match) => '${match[1]},');
      formattedAmount = parts.length > 1 ? '$wholeFormatted.${parts[1]}' : wholeFormatted;
    } catch (_) {}

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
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
          child: _currentStep == _AddStep.amount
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
      key: const ValueKey('amount_step_add'),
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

        // Header
        Center(
          child: Text(
            "New Transaction",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.getSecondaryText(context),
            ),
          ),
        ),
        SizedBox(height: 24.h),

        // Segmented Control (Expense / Income)
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _isIncome = false);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: !_isIncome
                        ? AppColors.getPrimaryText(context)
                        : AppColors.getSurface(context),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: !_isIncome
                          ? Colors.transparent
                          : AppColors.getDivider(context),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Expense",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: !_isIncome
                          ? AppColors.getBackground(context)
                          : AppColors.getPrimaryText(context),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _isIncome = true);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: _isIncome
                        ? AppColors.getPrimaryText(context)
                        : AppColors.getSurface(context),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: _isIncome
                          ? Colors.transparent
                          : AppColors.getDivider(context),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Income",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: _isIncome
                          ? AppColors.getBackground(context)
                          : AppColors.getPrimaryText(context),
                    ),
                  ),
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
          disabled: _amountString == '0' || _amountString == '0.0' || _amountString.isEmpty,
          onTap: () {
            setState(() {
              _currentStep = _AddStep.details;
            });
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // STEP 2: CATEGORY & METADATA DETAILS
  // ===========================================================================
  Widget _buildDetailsStep(BuildContext context, String formattedAmount) {
    return Column(
      key: const ValueKey('details_step_add'),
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
                  _currentStep = _AddStep.amount;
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
                color: _isIncome 
                    ? AppColors.getPositive(context).withOpacity(0.9)
                    : AppColors.getPrimaryText(context),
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
                if (!_isIncome) ...[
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
                    padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.getDivider(context)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Date",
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
                  "Note (Optional)",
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
                  hintText: "Add note",
                  fontSize: 14.sp,
                  paddingHeight: 12.h,
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),

        // Save Button
        Padding(
          padding: EdgeInsets.only(top: 16.h),
          child: Button(
            border: false,
            text: _isIncome ? "Add Income" : "Add Expense",
            disabled: !_isIncome && _selectedCategory == null,
            onTap: () async {
              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid == null) return;

              final amountDouble = double.tryParse(_amountString) ?? 0.0;
              final amountKobo = (amountDouble * 100).round();

              try {
                await ref.read(transactionServiceProvider).addTransaction(
                  userId: uid,
                  type: _isIncome ? TransactionType.income : TransactionType.expense,
                  category: _isIncome ? null : _selectedCategory,
                  amountKobo: amountKobo,
                  note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
                  transactionDate: _selectedDateTime,
                );

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${_isIncome ? 'Income' : 'Expense'} added successfully",
                        style: const TextStyle(fontFamily: 'Inter'),
                      ),
                      backgroundColor: _isIncome 
                          ? AppColors.getPositive(context)
                          : AppColors.getPrimaryText(context),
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
                        "Failed to add transaction: $e",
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
