/// Converts low-level auth/profile failures into useful, non-secret UI text.
class AuthErrorMessage {
  const AuthErrorMessage._();

  static String from(Object error) {
    final details = error.toString();
    final normalized = details.toLowerCase();

    if (normalized.contains('socketexception') ||
        normalized.contains('failed host lookup') ||
        normalized.contains('connection timed out')) {
      return 'Could not reach the sign-in service. Check your internet connection and try again.';
    }

    if (normalized.contains('row-level security') ||
        normalized.contains('violates row-level security') ||
        normalized.contains('42501')) {
      return 'Your account was created, but profile setup was blocked. Try logging in; if it repeats, contact support.';
    }

    if (normalized.contains('profiles') &&
        (normalized.contains('does not exist') ||
            normalized.contains('schema cache'))) {
      return 'The account database is not fully set up (profiles table missing). Please contact support.';
    }

    if (normalized.contains('23505') ||
        normalized.contains('duplicate key') ||
        normalized.contains('already exists')) {
      return 'That email or username is already in use. Try logging in or choose another username.';
    }

    // Keep unexpected backend details visible during beta testing; callers
    // should never include entered passwords or authorization headers here.
    return details.length <= 320 ? details : '${details.substring(0, 317)}…';
  }
}
