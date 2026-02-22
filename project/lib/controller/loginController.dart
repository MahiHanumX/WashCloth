import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:state_notifier/state_notifier.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../core/service/graphql_provider.dart';
import '../core/service/mutations/mutation_login.dart';
import 'package:shared_preferences/shared_preferences.dart';

final loginControllerProvider =
    StateNotifierProvider<LoginController, AsyncValue<bool>>(
      (ref) => LoginController(ref),
    );

class LoginController extends StateNotifier<AsyncValue<bool>> {
  final Ref ref;

  LoginController(this.ref) : super(const AsyncValue.data(false));

  Future<void> sendOTP(String phone) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final client = ref.read(graphQLClientProvider);
      final result = await client.mutate(
        MutationOptions(
          document: gql(sendOTPMutation),
          variables: {"phone": phone},
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['sendOTP'];
      if (data == null) {
        throw Exception('Server returned no response');
      }

      if (data['success'] == false) {
        throw Exception(data['message'] ?? 'Failed to send OTP');
      }

      // Log the code for testing as requested by the user
      print("OTP Code for testing: ${data['code']}");

      // Success: returning true will set the state to AsyncData(true)
      return true;
    });
  }

  Future<void> login(String phone) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final client = ref.read(graphQLClientProvider);
      final result = await client.mutate(
        MutationOptions(
          document: gql(loginMutation),
          variables: {
            "input": {"phone": phone},
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['sendOTP'];
      if (data == null) {
        throw Exception('Server returned no response');
      }

      if (data['success'] == false) {
        throw Exception(data['message'] ?? 'Failed to send OTP');
      }

      print("Login success, OTP Code: ${data['code']}");
      return true;
    });
  }

  Future<void> verifyOTP({
    required String phone,
    required String code,
    String? firstName,
    String? lastName,
  }) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final client = ref.read(graphQLClientProvider);
      final result = await client.mutate(
        MutationOptions(
          document: gql(verifyOTPMutation),
          variables: {
            "phone": phone,
            "code": code,
            "firstName": firstName,
            "lastName": lastName,
          },
        ),
      );

      if (result.hasException) {
        throw result.exception!;
      }

      final data = result.data?['verifyOTP'];
      if (data == null) {
        throw Exception('Server returned no response');
      }

      if (data['success'] == false) {
        throw Exception(data['message'] ?? 'Failed to verify OTP');
      }

      final token = data['accessToken'];
      if (token != null) {
        print("Verification success, Access Token: $token");
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
      }

      return true;
    });
  }
}
