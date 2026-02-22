import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:project/screen/AddPaymentScreen/AddPaymentMethodScreen.dart';
import 'package:project/screen/DeliveryAddScreen/DeliveryAddressScreen.dart';
import 'package:project/screen/DeliveryPartnerProfileScreen/DeliveryPartnerProfileScreen.dart';
import 'package:project/screen/EditProfileScreen/EditProfileScreen.dart';
import 'package:project/screen/MyAddressesScreen/MyAddressesScreen.dart';
import 'package:project/screen/MyWalletScreen/MyWalletScreen.dart';
import 'package:project/screen/PaymentMethodScreen/PaymentMethodScreen.dart';
import 'package:project/screen/TrackOrderScreen/TrackOrderScreen.dart';
import 'package:project/screen/TransactionHistoryScreen/TransactionHistoryScreen.dart';
import 'package:project/screen/homeScreen/HomeScreen.dart';
import 'package:project/screen/homeScreen/customizeScreen/CustomizeServiceScreen.dart';
import 'package:project/screen/homeScreen/serviceDeatails/ServiceDetailsScreen.dart';
import 'package:project/screen/homeScreen/serviceItemSelection/SelectItemsScreen.dart';
import 'package:project/screen/locationPermission/EnableLocationScreen.dart';
import 'package:project/screen/loginScreen/Login.dart';
import 'package:project/screen/loginScreen/OtpVerificationScreen.dart';
import 'package:project/screen/orderConfirm/OrderConfirmedScreen.dart';
import 'package:project/screen/orderSummary/OrderSummaryScreen.dart';
import 'package:project/screen/pickupAddScreen/SelectPickupAddressScreen.dart';
import 'package:project/screen/scheduleDeliveryScreen/SchedulePickupScreen.dart';
import 'package:project/screen/schedulePickupScreen/ScheduleDeliveryScreen.dart';
import 'package:project/screen/splashScreen/splashScreen.dart';
import 'package:project/screen/startScreen/startScreen.dart';

import '../../screen/pricingBreakdown/PricingBreakdownScreen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/login',
      name: 'home',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/startScreen',
      name: 'startScreen',
      builder: (context, state) => const startScreen(),
    ),
    GoRoute(
      path: '/otpVerification',
      name: 'otpVerification',
      builder: (context, state) {
        final phone = state.extra as String?;
        return OtpVerificationScreen(phone: phone);
      },
    ),
    GoRoute(
      path: '/locationEnable',
      name: 'locationEnableScreen',
      builder: (context, state) => const EnableLocationScreen(),
    ),
    GoRoute(
      path: '/Add-payment',
      name: 'AddPaymentMethodScreen',
      builder: (context, state) => const AddPaymentMethodScreen(),
    ),
    GoRoute(
      path: '/delivery-address',
      name: 'DeliveryScreen',
      builder: (context, state) => const DeliveryAddressScreen(),
    ),
    GoRoute(
      path: '/delivery-pat-pro-screen',
      name: 'DeliveryPatnerProfileScreen',
      builder: (context, state) => const DeliveryPartnerProfileScreen(),
    ),
    GoRoute(
      path: '/edit-profile',
      name: 'EditProfile',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/customize-order-screen',
      name: 'CustomizeOrderScreen',
      builder: (context, state) => const CustomizeServiceScreen(),
    ),
    GoRoute(
      path: '/service-details',
      name: 'ServiceDetails',
      builder: (context, state) => const ServiceDetailsScreen(),
    ),
    GoRoute(
      path: '/item-selection',
      name: 'SelectItemScreen',
      builder: (context, state) => const SelectItemsScreen(),
    ),
    GoRoute(
      path: '/home',
      name: 'homeScreen',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/my-address',
      name: 'MyAddressScreen',
      builder: (context, state) => const MyAddressesScreen(),
    ),
    GoRoute(
      path: '/my-wallet',
      name: 'myWalletScreen',
      builder: (context, state) => const MyWalletScreen(),
    ),
    GoRoute(
      path: '/order-confirm',
      name: 'orderConfirmScreen',
      builder: (context, state) => const OrderConfirmedScreen(),
    ),
    GoRoute(
      path: '/paymethod-screen',
      name: 'payMethodScreen',
      builder: (context, state) => const PaymentMethodScreen(),
    ),
    GoRoute(
      path: '/schedule-pickup',
      name: 'schedulePickupScreen',
      builder: (context, state) => const SchedulePickupScreen(),
    ),
    GoRoute(
      path: '/schedule-delivery',
      name: 'scheduleDeliveryScreen',
      builder: (context, state) => const ScheduleDeliveryScreen(),
    ),
    GoRoute(
      path: '/select-pickup',
      name: 'selectPickupeScreen',
      builder: (context, state) => const SelectPickupAddressScreen(),
    ),
    GoRoute(
      path: '/track-order',
      name: 'TrackOrderScreen',
      builder: (context, state) => const TrackOrderScreen(),
    ),
    GoRoute(
      path: '/transaction-history',
      name: 'transctionHistoryScreen',
      builder: (context, state) => const TransactionHistoryScreen(),
    ),
    GoRoute(
      path: '/order-summary',
      name: 'orderSummaryScreen',
      builder: (context, state) => const OrderSummaryScreen(),
    ),
    GoRoute(
      path: '/price-breakdown',
      name: 'priceBreakDown',
      builder: (context, state) => const PricingBreakdownScreen(),
    ),
  ],
  errorBuilder: (context, state) =>
      Scaffold(body: Center(child: Text('404: Page Not Found'))),
  debugLogDiagnostics: true,
);
