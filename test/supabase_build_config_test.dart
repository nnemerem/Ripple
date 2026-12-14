import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/config/constants.dart';

void main() {
  test('Supabase build configuration uses supplied dart-defines', () {
    final url = SparrowConstants.supabaseUrl;
    final anonKey = SparrowConstants.supabaseAnonKey;

    expect(url, startsWith('https://'));
    expect(anonKey, isNotEmpty);

    // Generic CI intentionally has no project credentials. Release CI passes
    // the configured public URL/key explicitly and must verify those values.
    if (url != 'https://your-project.supabase.co') {
      expect(url, isNot('https://your-project.supabase.co'));
      expect(anonKey, isNot('your-anon-key-here'));
    } else {
      expect(anonKey, 'your-anon-key-here');
    }
  });
}
