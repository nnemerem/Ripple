import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/config/constants.dart';

void main() {
  test('release build receives usable Supabase dart-defines', () {
    final url = SparrowConstants.supabaseUrl;
    final anonKey = SparrowConstants.supabaseAnonKey;

    expect(url, startsWith('https://'));
    expect(url, contains('.supabase.co'));
    expect(url, isNot('https://your-project.supabase.co'));
    expect(anonKey, isNotEmpty);
    expect(anonKey, isNot('your-anon-key-here'));
    // Do not print either secret to CI logs.
    expect(anonKey.length, greaterThan(100));
  });
}
