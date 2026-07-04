import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:peerpay/app/core/widgets/buttons.dart';
import 'package:peerpay/app/core/widgets/custom_text_field.dart';
import 'package:peerpay/app/core/widgets/loading_indicator.dart';
import 'package:peerpay/app/data/models/firebase/user_model.dart';
import 'package:peerpay/app/data/services/user_service.dart';
import 'package:peerpay/app/theme/colors.dart';

class EditProfileBottomSheet extends ConsumerStatefulWidget {
  final UserModel user;

  const EditProfileBottomSheet({super.key, required this.user});

  @override
  ConsumerState<EditProfileBottomSheet> createState() =>
      _EditProfileBottomSheetState();
}

class _EditProfileBottomSheetState
    extends ConsumerState<EditProfileBottomSheet> {
  late TextEditingController _nameController;
  YearOfStudy? _selectedYear;
  Faculty? _selectedFaculty;
  IncomeRange? _selectedIncome;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.displayName);
    _selectedYear = widget.user.yearOfStudy;
    _selectedFaculty = widget.user.faculty;
    _selectedIncome = widget.user.incomeRange;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showSelectionSheet<T>({
    required String title,
    required List<T> items,
    required T? currentValue,
    required String Function(T) getLabel,
    required Function(T) onSelected,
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
                      final label = getLabel(item);
                      final isSelected = item == currentValue;
                      return ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 24.w),
                        title: Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15.sp,
                            fontWeight: isSelected
                                ? FontWeight.w500
                                : FontWeight.w400,
                            color: isSelected
                                ? AppColors.getPrimaryText(context)
                                : AppColors.getSecondaryText(context),
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle,
                                color: AppColors.getPrimaryText(context),
                                size: 20.sp,
                              )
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
              color: AppColors.getBackground(context),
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
                          : AppColors.getSecondaryText(
                              context,
                            ).withOpacity(0.4),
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

  Future<void> _saveProfile() async {
    if (_selectedYear == null ||
        _selectedFaculty == null ||
        _selectedIncome == null)
      return;

    setState(() {
      _isSaving = true;
    });

    try {
      await ref
          .read(userServiceProvider)
          .completeProfileSetup(
            uid: widget.user.id,
            yearOfStudy: _selectedYear!,
            faculty: _selectedFaculty!,
            incomeRange: _selectedIncome!,
            displayName: _nameController.text.trim().isEmpty
                ? null
                : _nameController.text.trim(),
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Profile updated successfully",
              style: TextStyle(fontFamily: 'Inter'),
            ),
            backgroundColor: AppColors.getPrimaryText(context),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20.w),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Failed to update profile",
              style: TextStyle(fontFamily: 'Inter'),
            ),
            backgroundColor: AppColors.getNegative(context),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(20.w),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave =
        _selectedYear != null &&
        _selectedFaculty != null &&
        _selectedIncome != null &&
        !_isSaving;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
        top: 24.h,
        left: 24.w,
        right: 24.w,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Edit Profile",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getPrimaryText(context),
                    letterSpacing: -0.5,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.getSecondaryText(context),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Display Name
            Text(
              "Display Name",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.getSecondaryText(context),
              ),
            ),
            SizedBox(height: 8.h),
            CustomTextField(
              controller: _nameController,
              hintText: "Enter your name",
              textType: TextInputType.name,
            ),
            SizedBox(height: 20.h),

            // Year of Study
            _buildSelectorField(
              label: "Year of Study",
              value: _selectedYear?.label,
              placeholder: "Select study year",
              onTap: () {
                _showSelectionSheet<YearOfStudy>(
                  title: "Year of Study",
                  items: YearOfStudy.values,
                  currentValue: _selectedYear,
                  getLabel: (y) => y.label,
                  onSelected: (val) => setState(() => _selectedYear = val),
                );
              },
            ),
            SizedBox(height: 20.h),

            // Faculty
            _buildSelectorField(
              label: "Faculty",
              value: _selectedFaculty?.label,
              placeholder: "Select faculty",
              onTap: () {
                _showSelectionSheet<Faculty>(
                  title: "Faculty",
                  items: Faculty.values,
                  currentValue: _selectedFaculty,
                  getLabel: (f) => f.label,
                  onSelected: (val) => setState(() => _selectedFaculty = val),
                );
              },
            ),
            SizedBox(height: 20.h),

            // Income Range
            _buildSelectorField(
              label: "Monthly Income Range",
              value: _selectedIncome?.label,
              placeholder: "Select income range",
              onTap: () {
                _showSelectionSheet<IncomeRange>(
                  title: "Monthly Income Range",
                  items: IncomeRange.values,
                  currentValue: _selectedIncome,
                  getLabel: (i) => i.label,
                  onSelected: (val) => setState(() => _selectedIncome = val),
                );
              },
            ),
            SizedBox(height: 32.h),

            // Save Button
            _isSaving
                ? const Center(child: PeerPayLoader(height: 36))
                : Button(
                    text: "Save Changes",
                    border: false,
                    disabled: !canSave,
                    onTap: _saveProfile,
                  ),
          ],
        ),
      ),
    );
  }
}
