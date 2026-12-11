import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/config/constants.dart';

void main() {
  test('dart-defines are compiled into Sparrow configuration', () {
    expect(SparrowConstants.supabaseUrl, startsWith('https://'));
    expect(
      SparrowConstants.supabaseUrl,
      isNot('https://your-project.supabase.co'),
    );
    expect(SparrowConstants.supabaseAnonKey, isNotEmpty);
    expect(SparrowConstants.supabaseAnonKey, isNot('your-anon-key-here'));
  });
}
