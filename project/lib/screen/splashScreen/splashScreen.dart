import 'package:flutter/material.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:project/core/theme/theme.dart'; // Your theme
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startAppInitialization();
  }

  Future<void> _initializeApp() async {
    await Future.delayed(const Duration(seconds: 4));
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null && token.isNotEmpty) {
      if (mounted) context.go('/home');
    } else {
      if (mounted) context.go('/startScreen');
    }
  }

  void _startAppInitialization() {
    _initializeApp().then((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppColors appColors = theme.appColors;
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/splash_logo.png',
              width: screenSize.width * 0.8,
              fit: BoxFit.contain,
            ),
            SizedBox(height: AppSpacing.xxxl),
            SizedBox(
              width: AppSpacing.xxl,
              height: AppSpacing.xxl,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(appColors.primary),
                strokeWidth: 4,
                backgroundColor: appColors.primary.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
