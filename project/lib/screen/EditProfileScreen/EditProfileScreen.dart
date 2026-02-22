import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart'; // Ensure this path is correct

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _fullNameController = TextEditingController(text: "John Doe");
  final TextEditingController _emailController = TextEditingController(text: "john.doe@example.com");
  final TextEditingController _phoneController = TextEditingController(text: "+1 (555) 123-4567");
  final TextEditingController _dobController = TextEditingController(text: "05/15/1990");

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990, 5, 15),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).appColors.primary, // Header background color
              onPrimary: Theme.of(context).appColors.onPrimary, // Header text color
              onSurface: Theme.of(context).appColors.textPrimary, // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).appColors.primary, // Button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('MM/dd/yyyy').format(picked);
      });
    }
  }

  void _saveChanges() {
    // Implement save changes logic here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('changes_saved'.tr())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('edit_profile'.tr()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Theme.of(context).appColors.primaryLight,
                    child: Icon(
                      Icons.person,
                      size: 80,
                      color: Theme.of(context).appColors.onPrimary,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).appColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.camera_alt,
                          color: Theme.of(context).appColors.onPrimary,
                          size: 20,
                        ),
                        onPressed: () {
                          // Handle image selection
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.l.verticalSpacer,
            _buildTextField(
              controller: _fullNameController,
              label: 'full_name'.tr(),
              hint: 'enter_full_name'.tr(),
            ),
            AppSpacing.m.verticalSpacer,
            _buildTextField(
              controller: _emailController,
              label: 'email_address'.tr(),
              hint: 'enter_email'.tr(),
              keyboardType: TextInputType.emailAddress,
            ),
            AppSpacing.m.verticalSpacer,
            _buildTextField(
              controller: _phoneController,
              label: 'phone_number'.tr(),
              hint: 'enter_phone_number'.tr(),
              keyboardType: TextInputType.phone,
            ),
            AppSpacing.m.verticalSpacer,
            _buildDateField(
              controller: _dobController,
              label: 'date_of_birth'.tr(),
              onTap: () => _selectDate(context),
            ),
            AppSpacing.l.verticalSpacer,
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  // Navigate to change password screen
                },
                child: Text('change_password'.tr()),
              ),
            ),
            AppSpacing.xxxl.verticalSpacer,
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: ElevatedButton(
          onPressed: _saveChanges,
          child: Text('save_changes'.tr()),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).appColors.textSecondary,
          ),
        ),
        AppSpacing.xs.verticalSpacer,
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            // Apply theme from InputDecorationTheme
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).appColors.textSecondary,
          ),
        ),
        AppSpacing.xs.verticalSpacer,
        TextField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            suffixIcon: Icon(
              Icons.calendar_today,
              color: Theme.of(context).appColors.textSecondary,
              size: 20,
            ),
            isDense: true,
            // Apply theme from InputDecorationTheme
          ),
        ),
      ],
    );
  }
}

// Extension for vertical spacing
extension on double {
  Widget get verticalSpacer => SizedBox(height: this);
}