import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:project/core/theme/theme.dart'; // Assuming your theme.dart is here

class ServiceDetailsScreen extends StatefulWidget {
  const ServiceDetailsScreen({Key? key}) : super(key: key);

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  int _currentCarouselIndex = 0;
  final List<String> _imageUrls = [
    'https://via.placeholder.com/600x400/1E88E5/FFFFFF?text=Wash+Fold+1',
    'https://via.placeholder.com/600x400/4CAF50/FFFFFF?text=Wash+Fold+2',
    'https://via.placeholder.com/600x400/FF6F00/FFFFFF?text=Wash+Fold+3',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appColors.primary,
        foregroundColor: appColors.onPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'service_details'.tr(),
          style: textTheme.titleMedium?.copyWith(color: appColors.onPrimary),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_outlined),
            onPressed: () {
              // Handle share action
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageCarousel(context, appColors),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.m),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'express_wash_fold'.tr(),
                          style: textTheme.displayMedium?.copyWith(
                            color: appColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: [
                            Icon(Icons.star, color: appColors.warning, size: 18),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              '4.8 (${'150_reviews'.tr()})',
                              style: textTheme.bodySmall?.copyWith(
                                color: appColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.m),
                        Text(
                          '₹150 ${'onwards'.tr()}',
                          style: textTheme.displayMedium?.copyWith(
                            color: appColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.l),
                        _buildSectionHeader(
                          context,
                          'about_this_service'.tr(),
                          expanded: true, // Initially expanded as in the image
                        ),
                        const SizedBox(height: AppSpacing.s),
                        Text(
                          'about_service_description'.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: appColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.l),
                        _buildSectionHeader(
                          context,
                          'whats_included'.tr(),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _buildIncludedItem(context, 'washing'.tr(), true),
                        _buildIncludedItem(context, 'folding'.tr(), true),
                        _buildIncludedItem(context, '24_hour_turnaround'.tr(), true),
                        const SizedBox(height: AppSpacing.l),
                        _buildSectionHeader(
                          context,
                          'frequently_asked'.tr(),
                        ),
                        const SizedBox(height: AppSpacing.m),
                        _buildFAQItem(
                          context,
                          'how_long_does_it_take'.tr(),
                          'typically_24_hours'.tr(),
                        ),
                        const SizedBox(height: AppSpacing.m),
                        _buildFAQItem(
                          context,
                          'what_detergents_do_you_use'.tr(),
                          'eco_friendly_detergents'.tr(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomActionButton(context),
        ],
      ),
    );
  }

  Widget _buildImageCarousel(BuildContext context, AppColors appColors) {
    return Stack(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 240.0,
            viewportFraction: 1.0,
            autoPlay: true,
            onPageChanged: (index, reason) {
              setState(() {
                _currentCarouselIndex = index;
              });
            },
          ),
          items: _imageUrls.map((i) {
            return Builder(
              builder: (BuildContext context) {
                return Image.network(
                  i,
                  fit: BoxFit.cover,
                  width: MediaQuery.of(context).size.width,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: appColors.surfaceVariant,
                    alignment: Alignment.center,
                    child: Icon(Icons.broken_image, color: appColors.textHint, size: 50),
                  ),
                );
              },
            );
          }).toList(),
        ),
        Positioned(
          bottom: AppSpacing.s,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _imageUrls.asMap().entries.map((entry) {
              return GestureDetector(
                onTap: () => {}, // Implement carousel controller if needed
                child: Container(
                  width: AppSpacing.xs,
                  height: AppSpacing.xs,
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black)
                        .withOpacity(_currentCarouselIndex == entry.key ? 0.9 : 0.4),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {bool expanded = false}) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Icon(
          expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          color: appColors.textSecondary,
        ),
      ],
    );
  }

  Widget _buildIncludedItem(BuildContext context, String text, bool value) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          SizedBox(
            width: 24, // Standard checkbox size
            height: 24,
            child: Checkbox(
              value: value,
              onChanged: (bool? newValue) {
                // Checkboxes are displayed as checked and not interactable in the image.
                // If they need to be interactable, manage their state here.
              },
              activeColor: appColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: AppBorderRadius.small, // Match border radius
              ),
              side: BorderSide(color: appColors.borderDefault, width: 1.5),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium?.copyWith(color: appColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: textTheme.titleSmall?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          answer,
          style: textTheme.bodyMedium?.copyWith(
            color: appColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionButton(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: appColors.surface,
        boxShadow: [
          BoxShadow(
            color: appColors.overlay.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          // Handle "Select Items" action
          print('Select Items tapped!');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: appColors.primary,
          foregroundColor: appColors.onPrimary,
          minimumSize: const Size(double.infinity, 52), // Full width, fixed height
          shape: RoundedRectangleBorder(
            borderRadius: AppBorderRadius.large, // 10dp radius from theme.dart
          ),
          elevation: 0, // No extra elevation as container has shadow
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        ),
        child: Text(
          'select_items'.tr(),
          style: textTheme.labelLarge?.copyWith(
            color: appColors.onPrimary,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}