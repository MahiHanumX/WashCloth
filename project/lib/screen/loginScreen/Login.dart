import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart'; // Required for tr()
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../controller/loginController.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String? _phoneErrorText;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_validatePhone);
  }

  @override
  void dispose() {
    _phoneController.removeListener(_validatePhone);
    _phoneController.dispose();
    super.dispose();
  }

  void _validatePhone() {
    setState(() {
      String text = _phoneController.text;
      if (text.isEmpty) {
        _phoneErrorText = null;
      } else if (text.length != 10) {
        _phoneErrorText = tr('login.error_mobile_length');
      } else {
        _phoneErrorText = null;
      }
    });
  }

  void _handleLogin() async {
    if (_phoneErrorText == null && _phoneController.text.isNotEmpty) {
      final loginController = ref.read(loginControllerProvider.notifier);

      // Attempt login
      await loginController.sendOTP(_phoneController.text);

      if (mounted) {
        final state = ref.read(loginControllerProvider);
        state.when(
          data: (success) {
            if (success) {
              context.go('/otpVerification', extra: _phoneController.text);
            }
          },
          loading: () {},
          error: (error, _) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.toString())));
          },
        );
      }
    } else {
      setState(() {
        _phoneErrorText = tr('login.error_valid_mobile');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    const double screenPadding = 24.0;
    const double verticalSpacing = 16.0;
    const double smallVerticalSpacing = 8.0;
    const double largeVerticalSpacing = 32.0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textTheme.bodyLarge?.color),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: verticalSpacing * 2,
                  bottom: largeVerticalSpacing,
                ),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.phone_iphone,
                    color: colorScheme.onPrimary,
                    size: 50,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Text(
                tr('login.enter_mobile_title'), // "ENTER MOBILE NUMBER"
                style: textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.center,
              child: Text(
                tr(
                  'login.confirmation_code_subtitle',
                ), // "We will send you a confirmation code"
                style: textTheme.bodyMedium?.copyWith(
                  color: textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: largeVerticalSpacing),

            // Phone Input Field
            Text(
              tr('login.mobile_label'), // "Mobile Number"
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: smallVerticalSpacing),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText:
                    '9876543210', // Hint texts typically don't need translation if numeric, but can use tr() if needed
                counterText: "",
                prefixIcon: const Icon(Icons.phone_android_outlined),
                suffixIcon: _phoneController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.cancel_outlined),
                        onPressed: () {
                          _phoneController.clear();
                          _validatePhone();
                        },
                      )
                    : null,
                errorText: _phoneErrorText,
              ),
            ),

            const SizedBox(height: largeVerticalSpacing),

            // Main Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: ref
                    .watch(loginControllerProvider)
                    .maybeWhen(loading: () => null, orElse: () => _handleLogin),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                ),
                child: ref
                    .watch(loginControllerProvider)
                    .maybeWhen(
                      loading: () => const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      orElse: () => Text(
                        tr('login.continue_btn'), // "CONTINUE"
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontSize: 16.0,
                        ),
                      ),
                    ),
              ),
            ),

            const SizedBox(height: largeVerticalSpacing),

            // Social Login Section
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: smallVerticalSpacing,
                  ),
                  child: Text(
                    tr('login.or_continue'), // "Or continue with"
                    style: textTheme.bodyMedium?.copyWith(
                      color: textTheme.bodySmall?.color,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: largeVerticalSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      side: BorderSide(color: theme.dividerColor, width: 1.0),
                    ),
                    // Assuming you might want to use an icon for Google
                    child: const Icon(Icons.g_mobiledata, size: 28),
                  ),
                ),
                const SizedBox(width: verticalSpacing),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      backgroundColor: const Color(0xFF1877F2),
                      foregroundColor: Colors.white,
                    ),
                    child: const Icon(Icons.facebook),
                  ),
                ),
                const SizedBox(width: verticalSpacing),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                    ),
                    child: const Icon(Icons.apple),
                  ),
                ),
              ],
            ),

            const SizedBox(height: largeVerticalSpacing),

            Align(
              alignment: Alignment.center,
              child: Text.rich(
                TextSpan(
                  text: tr('login.no_account'), // "Don't have an account? "
                  style: textTheme.bodyMedium,
                  children: [
                    TextSpan(
                      text: tr('login.sign_up'), // "Sign Up"
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: largeVerticalSpacing),
          ],
        ),
      ),
    );
  }
}
