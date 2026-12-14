import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/utils/auth_error_message.dart';

void main() {
  group('AuthErrorMessage', () {
    test('maps DNS/network failures to a clear retry message', () {
      expect(
        AuthErrorMessage.from(Exception('Failed host lookup')),
        contains('internet connection'),
      );
    });

    test('explains profile row-level security failures', () {
      expect(
        AuthErrorMessage.from(Exception('code 42501 row-level security')),
        contains('profile setup was blocked'),
      );
    });

    test('identifies a missing profiles table', () {
      expect(
        AuthErrorMessage.from(Exception('relation profiles does not exist')),
        contains('profiles table missing'),
      );
    });

    test('preserves short unexpected backend details for diagnosis', () {
      expect(
        AuthErrorMessage.from(Exception('unexpected auth backend response')),
        contains('unexpected auth backend response'),
      );
    });

    test('bounds unexpectedly long error messages', () {
      final result = AuthErrorMessage.from(Exception('x' * 500));
      expect(result.length, lessThanOrEqualTo(320));
    });
  });
}
