const String sendOTPMutation = r'''
mutation SendOTP($phone: String!) {
  sendOTP(phone: $phone) {
    success
    message
    code
  }
}
''';

const String loginMutation = r'''
mutation Login($input: LoginInput!) {
    sendOTP(phone: "8209922192") {
        success
        message
        code
    }
}
''';

const String verifyOTPMutation = r'''
mutation VerifyOTP($phone: String!, $code: String!, $firstName: String, $lastName: String) {
  verifyOTP(
    phone: $phone, 
    code: $code, 
    input: { firstName: $firstName, lastName: $lastName }
  ) {
    success
    customer {
      id
      firstName
    }
    accessToken
  }
}
''';
