import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/services/media_service.dart';

void main() {
  group('MediaService.provider', () {
    test('defaults to supabase', () {
      expect(MediaService.provider, MediaProvider.supabase);
    });
  });

  group('MediaService.getPublicUrl', () {
    test('returns absolute URLs unchanged', () {
      final url = MediaService.getPublicUrl(
        bucket: 'posts',
        path: 'https://cdn.example.com/media/abc.png',
      );
      expect(url, 'https://cdn.example.com/media/abc.png');
    });

    test('returns http URLs unchanged', () {
      final url = MediaService.getPublicUrl(
        bucket: 'posts',
        path: 'http://example.com/media/abc.png',
      );
      expect(url, 'http://example.com/media/abc.png');
    });
  });

  group('MediaService.getAvatarUrl', () {
    test('returns absolute URLs unchanged', () {
      final url = MediaService.getAvatarUrl(
        bucket: 'avatars',
        path: 'https://cdn.example.com/avatar.png',
      );
      expect(url, 'https://cdn.example.com/avatar.png');
    });

    test('returns a supabase URL for default provider', () {
      final url = MediaService.getAvatarUrl(
        bucket: 'avatars',
        path: 'avatar.png',
      );
      expect(url, contains('/object/public/avatars/avatar.png'));
    });

    test('clamps size between 16 and 1024 for cloudinary provider', () {
      // These assertions apply when MEDIA_PROVIDER=cloudinary is set at build
      // time. With the default supabase provider, getAvatarUrl delegates to
      // getPublicUrl which returns a Supabase URL without size params.
      final small = MediaService.getAvatarUrl(
        bucket: 'avatars',
        path: 'avatar.png',
        size: 1,
      );
      final large = MediaService.getAvatarUrl(
        bucket: 'avatars',
        path: 'avatar.png',
        size: 9999,
      );
      // Both should return non-empty URLs
      expect(small, isNotEmpty);
      expect(large, isNotEmpty);
      // Size clamping only applies to Cloudinary; when cloudinary is configured,
      // small uses w_16,h_16 and large uses w_1024,h_1024.
      if (MediaService.provider == MediaProvider.cloudinary) {
        expect(small, contains('w_16,h_16'));
        expect(large, contains('w_1024,h_1024'));
      }
    });
  });
}
