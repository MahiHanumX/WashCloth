import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart'; // Adjust path to your theme.dart
import 'package:go_router/go_router.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../controller/home_controller.dart';
import '../../core/service/graphql_client.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appColors.background, // Match scaffold background
        elevation: 0,
        centerTitle: true,
        title: Text(
          'home'.tr(),
          style: textTheme.displaySmall?.copyWith(
            color: appColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none, color: appColors.textPrimary),
            onPressed: () {
              // Handle notification tap
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: appColors.surface),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'menu'.tr(),
                    style: textTheme.headlineSmall?.copyWith(
                      color: appColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              // Make the list of items scrollable and take remaining space
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero, // keep header aligned
                  children: [
                    ..._drawerItems(context).map((item) {
                      if (item['divider'] == true) return const Divider();
                      return _buildDrawerTile(
                        context,
                        icon: item['icon'] as IconData,
                        title: item['title'] as String,
                        route: item['route'] as String,
                      );
                    }).toList(),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text('logout'.tr()),
                onTap: () {
                  Navigator.of(context).pop();
                  context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(), // Smooth physical bounce feel
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.s),
            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: 'search_for_services'.tr(),
                prefixIcon: Icon(Icons.search, color: appColors.textSecondary),
                filled: true,
                fillColor:
                    appColors.surface, // Use surface for search bar background
                border: OutlineInputBorder(
                  borderRadius: AppBorderRadius.extraLarge, // 12dp radius
                  borderSide: BorderSide.none, // No border
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppBorderRadius.extraLarge,
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppBorderRadius.extraLarge,
                  borderSide: BorderSide(color: appColors.primary, width: 2.0),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                  horizontal: AppSpacing.m,
                ),
              ),
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.l),

            // Active Orders Section
            Text(
              'active_orders'.tr(),
              style: textTheme.titleMedium?.copyWith(
                color: appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: appColors.surface,
                borderRadius: AppBorderRadius.extraLarge,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: appColors.primaryLight.withOpacity(
                        0.2,
                      ), // Lighter primary with transparency
                      borderRadius: AppBorderRadius.medium, // 8dp
                    ),
                    child: Icon(
                      Icons.local_shipping,
                      color: appColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'moving_from_san'.tr(),
                          style: textTheme.titleSmall?.copyWith(
                            color: appColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'order_12345'.tr(),
                          style: textTheme.bodySmall?.copyWith(
                            color: appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'in_progress'.tr(),
                    style: textTheme.bodyMedium?.copyWith(
                      color: appColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.l),

            Text(
              'welcome_liam'.tr(),
              style: textTheme.displayMedium?.copyWith(
                color: appColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.l),

            // Service Categories (Horizontal Scroll)
            SizedBox(
              height: 260, // Accommodate taller cards
              child: Consumer(
                builder: (context, ref, child) {
                  final categoriesAsync = ref.watch(categoriesProvider);
                  return categoriesAsync.when(
                    data: (categories) {
                      if (categories.isEmpty) {
                        return Center(child: Text('no_services_found'.tr()));
                      }
                      return RepaintBoundary(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          scrollDirection: Axis.horizontal,
                          cacheExtent: 500,
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            final imagePath = category.image ?? "";
                            final fullPath = _resolveImageUrl(imagePath);

                            return Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.m,
                              ),
                              child: _buildServiceCard(
                                context,
                                imagePath: fullPath,
                                title: category.name,
                                subtitle: category.description ?? '',
                                onTap: () {
                                  context.go('/service-details');
                                },
                              ),
                            );
                          },
                        ),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) =>
                        Center(child: Text('Error: $error')),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.l),

            // Popular Categories Section (using all services data)
            Text(
              'popular_categories'.tr(),
              style: textTheme.titleMedium?.copyWith(
                color: appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            SizedBox(
              height: 260, // Accommodate taller cards
              child: Consumer(
                builder: (context, ref, child) {
                  final servicesAsync = ref.watch(servicesProvider);
                  return servicesAsync.when(
                    data: (services) {
                      if (services.isEmpty) {
                        return _buildServiceCard(
                          context,
                          imagePath:
                              "https://img.icons8.com/color/96/nothing-found.png",
                          title: 'no_services_found'.tr(),
                          subtitle: '',
                          onTap: () {},
                        );
                      }
                      return RepaintBoundary(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          scrollDirection: Axis.horizontal,
                          cacheExtent: 500,
                          itemCount: services.length,
                          itemBuilder: (context, index) {
                            final service = services[index];
                            final imagePath =
                                service.image != null &&
                                    service.image!.isNotEmpty
                                ? service.image!
                                : "https://via.placeholder.com/150";

                            final fullPath = _resolveImageUrl(imagePath);

                            return Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.m,
                              ),
                              child: _buildServiceCard(
                                context,
                                imagePath: fullPath,
                                title: service.name,
                                subtitle: service.description ?? '',
                                onTap: () {
                                  context.go('/service-details');
                                },
                              ),
                            );
                          },
                        ),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) =>
                        Center(child: Text('Error: $error')),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.l),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'home'.tr()),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'orders'.tr(),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'profile'.tr(),
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: appColors.primary,
        unselectedItemColor: appColors.textSecondary,
        onTap: _onItemTapped,
        backgroundColor: appColors.surface,
        type: BottomNavigationBarType.fixed, // Important for more than 3 items
        selectedLabelStyle: textTheme.bodySmall?.copyWith(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: textTheme.bodySmall?.copyWith(fontSize: 12.0),
      ),
    );
  }

  String _resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) {
      return "https://via.placeholder.com/150";
    }

    if (path.startsWith('http')) {
      // Fix potential localhost issues for physical devices
      return path.replaceAll('localhost', '192.168.1.41');
    }

    // Standardize slashes (fix Windows-style backslashes from DB)
    String normalized = path.replaceAll('\\', '/');

    // Remove leading slash if present to join correctly
    if (normalized.startsWith('/')) {
      normalized = normalized.substring(1);
    }

    // Common backend practice: If path doesn't start with 'uploads/' or 'public/',
    // it might need one. We'll try to detect if it's missing.
    // However, usually the DB stores either 'uploads/file.jpg' or 'file.jpg'.
    // If it's just 'file.jpg', it almost certainly needs '/uploads/' prefix.
    if (!normalized.startsWith('uploads/') &&
        !normalized.startsWith('public/')) {
      // Only prepend uploads if it's a relative path that looks like a filename
      // This is a common heuristic for NestJS/Express setups.
      normalized = 'uploads/$normalized';
    }

    return '${AppGraphQLClient.baseUrl}/$normalized';
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required String imagePath,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            // Floating Card (Image Only)
            Container(
              height: 200,
              width: 160,
              decoration: BoxDecoration(
                color: appColors.surface,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: CachedNetworkImage(
                  imageUrl: imagePath,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  fadeOutDuration: const Duration(milliseconds: 200),
                  fadeInDuration: const Duration(milliseconds: 400),
                  placeholder: (context, url) => Container(
                    color: appColors.primary.withOpacity(0.05),
                    child: Center(
                      child: Icon(
                        Icons.image_outlined,
                        color: appColors.primary.withOpacity(0.1),
                        size: 32,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: appColors.primary.withOpacity(0.05),
                    child: Icon(
                      Icons.category_outlined,
                      color: appColors.primary.withOpacity(0.2),
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Name label outside the card at the bottom
            Text(
              title,
              style: textTheme.titleSmall?.copyWith(
                color: appColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    final theme = Theme.of(context);
    final appColors = theme.appColors;
    final textTheme = theme.textTheme;

    return ListTile(
      leading: Icon(icon, color: appColors.textPrimary),
      title: Text(
        title,
        style: textTheme.bodyLarge?.copyWith(color: appColors.textPrimary),
      ),
      onTap: () {
        Navigator.of(context).pop();
        // navigate using go_router
        context.go(route);
      },
    );
  }

  List<Map<String, dynamic>> _drawerItems(BuildContext context) {
    // Use translation keys as titles; change keys if you have different ones
    return [
      {'icon': Icons.login, 'title': 'login'.tr(), 'route': '/login'},
      {
        'icon': Icons.phone_android,
        'title': 'otp_verification'.tr(),
        'route': '/otpVerification',
      },
      {
        'icon': Icons.location_on,
        'title': 'enable_location'.tr(),
        'route': '/locationEnable',
      },
      {'divider': true},
      {
        'icon': Icons.payment,
        'title': 'add_payment'.tr(),
        'route': '/Add-payment',
      },
      {
        'icon': Icons.location_city,
        'title': 'delivery_address'.tr(),
        'route':
            '/'
            'delivery-address',
      },
      {
        'icon': Icons.person,
        'title': 'delivery_partner_profile'.tr(),
        'route': '/delivery-pat-pro-screen',
      },
      {
        'icon': Icons.edit,
        'title': 'edit_profile'.tr(),
        'route': '/edit-profile',
      },
      {
        'icon': Icons.build,
        'title': 'customize_order'.tr(),
        'route': '/customize-order-screen',
      },
      {
        'icon': Icons.info,
        'title': 'service_details'.tr(),
        'route': '/service-details',
      },
      {
        'icon': Icons.list,
        'title': 'item_selection'.tr(),
        'route': '/item-selection',
      },
      {'divider': true},
      {
        'icon': Icons.home_filled,
        'title': 'app_home'.tr(),
        'route': '/home',
      }, // optional duplicate if needed
      {
        'icon': Icons.location_on_outlined,
        'title': 'my_address'.tr(),
        'route': '/my-address',
      },
      {
        'icon': Icons.account_balance_wallet,
        'title': 'my_wallet'.tr(),
        'route': '/my-wallet',
      },
      {
        'icon': Icons.check_circle,
        'title': 'order_confirm'.tr(),
        'route': '/order-confirm',
      },
      {
        'icon': Icons.payment_outlined,
        'title': 'pay_method'.tr(),
        'route': '/paymethod-screen',
      },
      {
        'icon': Icons.schedule,
        'title': 'schedule_pickup'.tr(),
        'route': '/schedule-pickup',
      },
      {
        'icon': Icons.delivery_dining,
        'title': 'schedule_delivery'.tr(),
        'route': '/schedule-delivery',
      },
      {
        'icon': Icons.place,
        'title': 'select_pickup'.tr(),
        'route': '/select-pickup',
      },
      {
        'icon': Icons.location_on,
        'title': 'enable_location'.tr(),
        'route': '/locationEnable',
      },
      {
        'icon': Icons.track_changes,
        'title': 'track_order'.tr(),
        'route': '/track-order',
      },
      {
        'icon': Icons.history,
        'title': 'transaction_history'.tr(),
        'route': '/transaction-history',
      },
    ];
  }
}
