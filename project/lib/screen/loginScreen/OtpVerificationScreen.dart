import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:project/core/theme/theme.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../controller/loginController.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String? phone;
  const OtpVerificationScreen({Key? key, this.phone}) : super(key: key);

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  Timer? _timer;
  int _secondsRemaining = 45;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
      }
    });
  }

  void _onVerifyPressed() async {
    final otp = _otpControllers.map((controller) => controller.text).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 6-digit OTP')),
      );
      return;
    }

    final loginController = ref.read(loginControllerProvider.notifier);
    final phone = widget.phone ?? "+1234567890"; // Fallback if phone not passed

    debugPrint('Verifying OTP: $otp for phone: $phone');

    await loginController.verifyOTP(
      phone: phone,
      code: otp,
      firstName: "John", // Default as per your mutation example
      lastName: "Doe", // Default as per your mutation example
    );

    if (mounted) {
      final state = ref.read(loginControllerProvider);
      state.when(
        data: (success) {
          if (success) {
            context.go('/home');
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
  }

  void _onResendPressed() {
    _startTimer();
  }

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.appColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.appColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: AppSpacing.xxl),
            Text(
              'verify_your_phone'.tr(),
              style: theme.textTheme.displayMedium!.copyWith(
                color: theme.appColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.m),
            Text(
              'enter_6_digit_code_sent_to'.tr() +
                  (widget.phone != null
                      ? ' ${widget.phone}'
                      : ' +91-XXXX-XXXX-98'),
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.appColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.xxl),

            // OTP BOXES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                6,
                (index) => SizedBox(
                  width: 50,
                  height: 56,
                  child: TextField(
                    controller: _otpControllers[index],
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge!.copyWith(
                      color: theme.appColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      counterText: "",
                      filled: true,
                      fillColor: theme.appColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: AppBorderRadius.medium,
                        borderSide: BorderSide(
                          color: theme.appColors.borderDefault,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 5) {
                        FocusScope.of(context).nextFocus();
                      }
                    },
                  ),
                ),
              ),
            ),

            SizedBox(height: AppSpacing.xxl),

            // RESEND TIMER
            Text(
              _secondsRemaining > 0
                  ? 'resend_otp_in'.tr(
                      namedArgs: {'seconds': '$_secondsRemaining'},
                    )
                  : 'resend_otp_now'.tr(),
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.appColors.textSecondary,
              ),
            ),

            if (_secondsRemaining == 0)
              TextButton(
                onPressed: _onResendPressed,
                child: Text(
                  'resend_now'.tr(),
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: theme.appColors.primary,
                  ),
                ),
              ),

            SizedBox(height: AppSpacing.xl),

            // VERIFY BUTTON
            ElevatedButton(
              onPressed: ref
                  .watch(loginControllerProvider)
                  .maybeWhen(
                    loading: () => null,
                    orElse: () => _onVerifyPressed,
                  ),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.appColors.primaryLight,
                foregroundColor: theme.appColors.onPrimary,
                minimumSize: const Size(double.infinity, 52.0),
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorderRadius.extraLarge,
                ),
                elevation: 0,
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
                      'verify'.tr(),
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: theme.appColors.onPrimary,
                        fontSize: 16.0,
                      ),
                    ),
                  ),
            ),

            SizedBox(height: AppSpacing.l),

            // CALL ME OPTION
            TextButton(
              onPressed: () {},
              child: Text(
                'didnt_receive_call_me'.tr(),
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.appColors.primary,
                  fontSize: 14.0,
                ),
              ),
            ),

            SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
