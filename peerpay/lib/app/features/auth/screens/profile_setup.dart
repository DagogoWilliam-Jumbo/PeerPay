import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peerpay/app/data/services/auth_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:peerpay/app/core/widgets/buttons.dart';
import 'package:peerpay/app/core/widgets/custom_text_field.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/theme/colors.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _displayNameController = TextEditingController();
  String? selectedYear;
  String? selectedFaculty;
  String? selectedIncome;
  bool isProcessing = false;
  Future<void>? _profileSaveFuture;

  final List<String> years = [
    "100 Level",
    "200 Level",
    "300 Level",
    "400 Level",
    "500 Level",
    // "Postgraduate", // TODO: Add later when ready
  ];

  final List<String> faculties = [
    "School of Science and Technology (SST)",
    "School of Management and Social Sciences (SMSS)",
    "School of Media and Communication (SMC)",
  ];

  final List<String> incomeRanges = [
    "Below ₦50,000",
    "₦50,000 – ₦100,000",
    "₦100,000 – ₦200,000",
    "₦200,000 – ₦350,000",
    "Above ₦350,000",
  ];

  @override
  void initState() {
    super.initState();
    final name = FirebaseAuth.instance.currentUser?.displayName;
    if (name != null && name.isNotEmpty) {
      _displayNameController.text = name;
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  void _showSelectionSheet({
    required String title,
    required List<String> items,
    required String? currentValue,
    required Function(String) onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.getSurface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getPrimaryText(context),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isSelected = item == currentValue;
                      return ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 24.w),
                        title: Text(
                          item,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15.sp,
                            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                            color: isSelected 
                                ? AppColors.getPrimaryText(context)
                                : AppColors.getSecondaryText(context),
                          ),
                        ),
                        trailing: isSelected 
                            ? Icon(Icons.check_circle, color: AppColors.getPrimaryText(context), size: 20.sp)
                            : null,
                        onTap: () {
                          onSelected(item);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectorField({
    required String label,
    required String? value,
    required String placeholder,
    required VoidCallback onTap,
  }) {
    final hasValue = value != null && value.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.getSecondaryText(context),
          ),
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColors.getDivider(context),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    hasValue ? value : placeholder,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15.sp,
                      color: hasValue 
                          ? AppColors.getPrimaryText(context) 
                          : AppColors.getSecondaryText(context).withOpacity(0.4),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.getSecondaryText(context),
                  size: 20.sp,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _startProfileSave() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return Future.error(StateError('Not signed in'));
    }

    final year = YearOfStudy.fromLabel(selectedYear);
    final faculty = Faculty.fromLabel(selectedFaculty);
    final income = IncomeRange.fromLabel(selectedIncome);

    if (year == null || faculty == null || income == null) {
      return Future.error(StateError('Invalid profile selections'));
    }

    return ref.read(userServiceProvider).completeProfileSetup(
      uid: uid,
      yearOfStudy: year,
      faculty: faculty,
      incomeRange: income,
      displayName: _displayNameController.text.trim().isEmpty
          ? null
          : _displayNameController.text.trim(),
    );
  }

  void _onContinue() {
    if (FirebaseAuth.instance.currentUser?.uid == null) return;

    setState(() {
      _profileSaveFuture = _startProfileSave();
      isProcessing = true;
    });
  }

  void _onPrepFailed(Object error) {
    if (!mounted) return;
    setState(() {
      isProcessing = false;
      _profileSaveFuture = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Could not save your profile. Please try again.',
          style: const TextStyle(fontFamily: 'Inter'),
        ),
        backgroundColor: AppColors.getPrimaryText(context),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(20.w),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canContinue = selectedYear != null &&
        selectedFaculty != null &&
        selectedIncome != null;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        child: isProcessing && _profileSaveFuture != null
            ? DashboardPrepLayout(
                key: const ValueKey('prep_layout'),
                year: selectedYear ?? '',
                faculty: selectedFaculty ?? '',
                income: selectedIncome ?? '',
                saveFuture: _profileSaveFuture!,
                onComplete: () {},
                onError: _onPrepFailed,
              )
            : SafeArea(
                key: const ValueKey('setup_layout'),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                icon: Icon(Icons.arrow_back, color: AppColors.getPrimaryText(context)),
                                padding: EdgeInsets.zero,
                                alignment: Alignment.centerLeft,
                                onPressed: () => AuthService.signOut(),
                              ),
                            ),
                            SizedBox(height: 24.h),
                            
                            Text(
                              "Set up your profile",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.getPrimaryText(context),
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              "We use this information to compare you with similar students.",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14.sp,
                                height: 1.4,
                                color: AppColors.getSecondaryText(context),
                              ),
                            ),
                            
                            SizedBox(height: 36.h),

                            // Year of Study
                            _buildSelectorField(
                              label: "Year of Study",
                              value: selectedYear,
                              placeholder: "Select your level",
                              onTap: () {
                                _showSelectionSheet(
                                  title: "Year of Study",
                                  items: years,
                                  currentValue: selectedYear,
                                  onSelected: (val) => setState(() => selectedYear = val),
                                );
                              },
                            ),

                            SizedBox(height: 24.h),

                            // Faculty / School
                            _buildSelectorField(
                              label: "Faculty / School",
                              value: selectedFaculty,
                              placeholder: "Select your faculty",
                              onTap: () {
                                _showSelectionSheet(
                                  title: "Faculty / School",
                                  items: faculties,
                                  currentValue: selectedFaculty,
                                  onSelected: (val) => setState(() => selectedFaculty = val),
                                );
                              },
                            ),

                            SizedBox(height: 24.h),

                            // Monthly Income Range (Chips)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Monthly Income Range",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.getSecondaryText(context),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  "Estimate your average monthly allowance or income.",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12.sp,
                                    color: AppColors.getSecondaryText(context),
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                Wrap(
                                  spacing: 12.w,
                                  runSpacing: 12.h,
                                  children: incomeRanges.map((range) {
                                    final isSelected = selectedIncome == range;
                                    return GestureDetector(
                                      onTap: () => setState(() => selectedIncome = range),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                                        decoration: BoxDecoration(
                                          color: isSelected 
                                              ? AppColors.getPrimaryText(context) 
                                              : AppColors.getSurface(context),
                                          borderRadius: BorderRadius.circular(100.r), // pill shape
                                          border: Border.all(
                                            color: isSelected
                                                ? Colors.transparent
                                                : AppColors.getDivider(context),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          range,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 14.sp,
                                            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                                            color: isSelected 
                                                ? AppColors.getBackground(context) 
                                                : AppColors.getPrimaryText(context),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                SizedBox(height: 20.h),
                                Row(
                                  children: [
                                    Icon(
                                      LucideIcons.userLock,
                                      size: 14.sp,
                                      color: AppColors.getSecondaryText(context).withOpacity(0.5),
                                    ),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Text(
                                        "All data is anonymized. Other students cannot see your personal details.",
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12.sp,
                                          height: 1.3,
                                          color: AppColors.getSecondaryText(context).withOpacity(0.5),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            SizedBox(height: 24.h),

                            Text(
                              "Display name (optional)",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.getSecondaryText(context),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            CustomTextField(
                              controller: _displayNameController,
                              hintText: "How should we call you?",
                              textType: TextInputType.name,
                            ),

                            SizedBox(height: 32.h),
                          ],
                        ),
                      ),
                    ),
                    
                    // Bottom Action Area
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                      child: Button(
                        text: "Continue",
                        border: false,
                        disabled: !canContinue,
                        onTap: _onContinue,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class DashboardPrepLayout extends StatefulWidget {
  final String year;
  final String faculty;
  final String income;
  final Future<void> saveFuture;
  final VoidCallback onComplete;
  final void Function(Object error) onError;

  const DashboardPrepLayout({
    super.key,
    required this.year,
    required this.faculty,
    required this.income,
    required this.saveFuture,
    required this.onComplete,
    required this.onError,
  });

  @override
  State<DashboardPrepLayout> createState() => _DashboardPrepLayoutState();
}

class _DashboardPrepLayoutState extends State<DashboardPrepLayout> with TickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;
  
  int currentStep = 0;
  List<String> steps = [];
  String shortFaculty = "";

  @override
  void initState() {
    super.initState();
    
    // Get short name of faculty if it's long
    shortFaculty = widget.faculty;
    if (widget.faculty.contains("(")) {
      final startIndex = widget.faculty.indexOf("(");
      final endIndex = widget.faculty.indexOf(")");
      if (startIndex != -1 && endIndex != -1) {
        shortFaculty = widget.faculty.substring(startIndex + 1, endIndex);
      }
    }

    steps = [
      "Analyzing $shortFaculty spending benchmarks...",
      "Calibrating lifestyle data for ${widget.year}...",
      "Configuring peer comparison charts for ${widget.income}...",
      "Generating personalized insights...",
      "Dashboard ready!"
    ];

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _progressAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    )..addListener(() {
        setState(() {
          double progress = _progressAnimation.value;
          int index = (progress * (steps.length - 1)).floor();
          if (index != currentStep && index < steps.length) {
            currentStep = index;
          }
        });
      });

    Future.wait([
      _progressController.forward(),
      widget.saveFuture,
    ]).then((_) {
      if (mounted) widget.onComplete();
    }).catchError((Object error) {
      if (mounted) widget.onError(error);
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        final progressValue = _progressAnimation.value;
        final percentage = (progressValue * 100).toInt();

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                // Dynamic Micro-Animation (three bars animating representing data analysis)
                PeerPayLoader(
                  height: 60,
                  barWidth: 8,
                  value: progressValue,
                ),
                SizedBox(height: 48.h),
                // Percentage text
                Text(
                  "$percentage%",
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 48.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.getPrimaryText(context),
                  ),
                ),
                SizedBox(height: 24.h),
                // Current Step explanation
                SizedBox(
                  height: 48.h, // fixed height to prevent text wrap jumps
                  child: Text(
                    steps[currentStep],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15.sp,
                      color: AppColors.getPrimaryText(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                // Subtle step checklist
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(steps.length - 1, (index) {
                    final isDone = currentStep > index;
                    final isCurrent = currentStep == index;
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      child: Row(
                        children: [
                          Icon(
                            isDone 
                                ? Icons.check_circle_rounded 
                                : isCurrent 
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                            color: isDone 
                                ? AppColors.getPrimaryText(context)
                                : isCurrent 
                                    ? AppColors.getPrimaryText(context)
                                    : AppColors.getSecondaryText(context).withOpacity(0.3),
                            size: 16.sp,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            _getStepTitle(index, shortFaculty, widget.year, widget.income),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.sp,
                              color: isDone 
                                  ? AppColors.getPrimaryText(context)
                                  : isCurrent 
                                      ? AppColors.getPrimaryText(context)
                                      : AppColors.getSecondaryText(context).withOpacity(0.3),
                              fontWeight: isCurrent ? FontWeight.w500 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                const Spacer(),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getStepTitle(int index, String faculty, String year, String income) {
    switch (index) {
      case 0:
        return "Analyzing $faculty benchmarks";
      case 1:
        return "Calibrating $year lifestyles";
      case 2:
        return "Configuring $income brackets";
      case 3:
        return "Generating insights";
      default:
        return "";
    }
  }
}
