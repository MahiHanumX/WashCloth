import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart' as AppTheme; // Alias to avoid conflicts
import 'package:go_router/go_router.dart';
class CustomizeServiceScreen extends StatefulWidget {
  const CustomizeServiceScreen({Key? key}) : super(key: key);

  @override
  State<CustomizeServiceScreen> createState() => _CustomizeServiceScreenState();
}

class _CustomizeServiceScreenState extends State<CustomizeServiceScreen> {
  String? _selectedFabricType;
  String? _selectedIroningOption;
  String? _selectedFragrance;
  final List<String> _stainDetails = [];
  bool _stainDetailsExpanded = false;

  bool _stainRemovalEnabled = false;
  bool _speedWashEnabled = false;
  bool _waterproofingEnabled = false;
  bool _fragranceBoostEnabled = false;

  int _calculateAddOnPrice() {
    int price = 0;
    if (_stainRemovalEnabled) price += 50;
    if (_speedWashEnabled) price += 100;
    if (_waterproofingEnabled) price += 75;
    if (_fragranceBoostEnabled) price += 25;
    return price;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('customize_service_title'.tr()),
        centerTitle: false,
        backgroundColor: appColors.background,
        elevation: 0,
        foregroundColor: appColors.textPrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.AppSpacing.m),
            child: Center(
              child: Text(
                'step_2_of_6'.tr(),
                style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppTheme.AppSpacing.l),

                // FABRIC TYPE
                Text(
                  'fabric_type'.tr().toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                Wrap(
                  spacing: AppTheme.AppSpacing.xs,
                  runSpacing: AppTheme.AppSpacing.xs,
                  children: [
                    _buildChip('cotton'.tr(), 'Cotton'),
                    _buildChip('silk'.tr(), 'Silk'),
                    _buildChip('wool'.tr(), 'Wool'),
                    _buildChip('synthetic'.tr(), 'Synthetic'),
                    _buildChip('blend'.tr(), 'Blend'),
                  ],
                ),
                const SizedBox(height: AppTheme.AppSpacing.l),

                // IRONING
                Text(
                  'ironing'.tr().toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                _buildRadioTile(
                  title: 'no_ironing'.tr(),
                  value: 'No ironing',
                  groupValue: _selectedIroningOption,
                  onChanged: (value) {
                    setState(() {
                      _selectedIroningOption = value;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                _buildRadioTile(
                  title: 'light_ironing'.tr(),
                  value: 'Light ironing',
                  groupValue: _selectedIroningOption,
                  onChanged: (value) {
                    setState(() {
                      _selectedIroningOption = value;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                _buildRadioTile(
                  title: 'heavy_ironing'.tr(),
                  value: 'Heavy ironing',
                  groupValue: _selectedIroningOption,
                  onChanged: (value) {
                    setState(() {
                      _selectedIroningOption = value;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.AppSpacing.l),

                // SPECIAL INSTRUCTIONS
                Text(
                  'special_instructions'.tr().toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                TextField(
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'any_special_care_instructions'.tr(),
                    fillColor: appColors.background,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppTheme.AppBorderRadius.large,
                      borderSide: BorderSide(color: appColors.borderDefault, width: 1.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppTheme.AppBorderRadius.large,
                      borderSide: BorderSide(color: appColors.borderFocus, width: 2.0),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.AppSpacing.l),

                // STAIN DETAILS
                Text(
                  'stain_details'.tr().toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _stainDetailsExpanded = !_stainDetailsExpanded;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
                    decoration: BoxDecoration(
                      color: appColors.surface,
                      borderRadius: AppTheme.AppBorderRadius.large,
                      border: Border.all(color: appColors.borderDefault),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'yes_there_are_stains'.tr(),
                                style: textTheme.bodyMedium,
                              ),
                            ),
                            Icon(
                              _stainDetailsExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: appColors.textSecondary,
                            ),
                          ],
                        ),
                        if (_stainDetailsExpanded) ...[
                          const SizedBox(height: AppTheme.AppSpacing.m),
                          _buildCheckboxTile('oil_grease'.tr(), 'Oil/Grease'),
                          _buildCheckboxTile('coffee_tea'.tr(), 'Coffee/Tea'),
                          _buildCheckboxTile('wine'.tr(), 'Wine'),
                          _buildCheckboxTile('ink'.tr(), 'Ink'),
                          _buildCheckboxTile('other'.tr(), 'Other'),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.AppSpacing.l),

                // FRAGRANCE
                Text(
                  'fragrance'.tr().toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                DropdownButtonFormField<String>(
                  value: _selectedFragrance,
                  decoration: InputDecoration(
                    hintText: 'select_fragrance'.tr(),
                    filled: true,
                    fillColor: appColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.m, vertical: AppTheme.AppSpacing.s),
                    border: OutlineInputBorder(
                      borderRadius: AppTheme.AppBorderRadius.large,
                      borderSide: BorderSide(color: appColors.borderDefault, width: 1.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppTheme.AppBorderRadius.large,
                      borderSide: BorderSide(color: appColors.borderDefault, width: 1.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppTheme.AppBorderRadius.large,
                      borderSide: BorderSide(color: appColors.borderFocus, width: 2.0),
                    ),
                  ),
                  dropdownColor: appColors.surface,
                  icon: Icon(Icons.keyboard_arrow_down, color: appColors.textSecondary),
                  style: textTheme.bodyMedium,
                  items: <String>['Fresh Linen', 'Lavender', 'Citrus', 'Unscented'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value.tr()),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedFragrance = newValue;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.AppSpacing.l),

                // ADD-ONS
                Text(
                  'add_ons'.tr().toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
                ),
                const SizedBox(height: AppTheme.AppSpacing.s),
                _buildAddOnTile(
                  'stain_removal'.tr(),
                  ' (+₹50)',
                  _stainRemovalEnabled,
                      (value) {
                    setState(() {
                      _stainRemovalEnabled = value!;
                    });
                  },
                ),
                _buildAddOnTile(
                  'speed_wash'.tr(),
                  ' (24 hours) (+₹100)',
                  _speedWashEnabled,
                      (value) {
                    setState(() {
                      _speedWashEnabled = value!;
                    });
                  },
                ),
                _buildAddOnTile(
                  'waterproofing_treatment'.tr(),
                  ' (+₹75)',
                  _waterproofingEnabled,
                      (value) {
                    setState(() {
                      _waterproofingEnabled = value!;
                    });
                  },
                ),
                _buildAddOnTile(
                  'fragrance_boost'.tr(),
                  ' (+₹25)',
                  _fragranceBoostEnabled,
                      (value) {
                    setState(() {
                      _fragranceBoostEnabled = value!;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.AppSpacing.l),

                // Price Summary Card
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: AppTheme.AppBorderRadius.large,
                    image: const DecorationImage(
                      image: AssetImage('assets/images/price_summary_bg.png'), // Replace with your image asset
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.AppSpacing.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'base_service'.tr(args: ['550']),
                          style: textTheme.headlineLarge?.copyWith(
                            color: appColors.textInverse,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'add_ons_total'.tr(args: ['${_calculateAddOnPrice()}', '${550 + _calculateAddOnPrice()}']),
                          style: textTheme.bodyMedium?.copyWith(
                            color: appColors.textInverse.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.AppSpacing.xxl * 2), // Extra space for the fixed button
              ],
            ),
          ),
          // Fixed Bottom Button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: appColors.background, // Match background to avoid cut-off look
              padding: const EdgeInsets.all(AppTheme.AppSpacing.m),
              child: ElevatedButton(
                onPressed: () {
                  context.go('/select-pickup');
                },
                child: Text('continue'.tr()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, String value) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    final isSelected = _selectedFabricType == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFabricType = selected ? value : null;
        });
      },
      selectedColor: appColors.primary,
      disabledColor: appColors.background,
      backgroundColor: appColors.background,
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: isSelected ? appColors.onPrimary : appColors.textPrimary,
      ),
      side: BorderSide(
        color: isSelected ? appColors.primary : appColors.borderDefault,
        width: isSelected ? 0 : 1.0,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppTheme.AppBorderRadius.large,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.s, vertical: AppTheme.AppSpacing.xs),
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String value,
    required String? groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Container(
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: AppTheme.AppBorderRadius.large,
        border: Border.all(
          color: groupValue == value ? appColors.primary : appColors.borderDefault,
          width: groupValue == value ? 2.0 : 1.0,
        ),
      ),
      child: RadioListTile<String>(
        title: Text(title, style: textTheme.bodyMedium),
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        activeColor: appColors.primary,
        dense: true,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.AppSpacing.m),
        shape: RoundedRectangleBorder(borderRadius: AppTheme.AppBorderRadius.large),
      ),
    );
  }

  Widget _buildCheckboxTile(String title, String value) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return CheckboxListTile(
      title: Text(title, style: textTheme.bodyMedium),
      value: _stainDetails.contains(value),
      onChanged: (bool? checked) {
        setState(() {
          if (checked!) {
            _stainDetails.add(value);
          } else {
            _stainDetails.remove(value);
          }
        });
      },
      activeColor: appColors.primary,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  Widget _buildAddOnTile(String title, String price, bool value, ValueChanged<bool?> onChanged) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return SwitchListTile(
      title: RichText(
        text: TextSpan(
          text: title,
          style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
          children: <TextSpan>[
            TextSpan(
              text: price,
              style: textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
            ),
          ],
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: appColors.primary,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }
}