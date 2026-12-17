import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/core/services/app_preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory preferencesDirectory;
  final preferences = AppPreferencesService();

  setUp(() async {
    preferencesDirectory = await Directory.systemTemp.createTemp(
      'sparrow_notification_preferences_',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
      if (call.method == 'getApplicationDocumentsDirectory') {
        return preferencesDirectory.path;
      }
      return null;
    });
    await preferences.init();
  });

  tearDown(() async {
    await preferences.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    await preferencesDirectory.delete(recursive: true);
  });

  test('notification preferences and hidden posts survive reopening Hive', () async {
    await preferences.setHiddenChirpIds(['chirp-a', 'chirp-b']);
    await preferences.setNotificationPreferences({
      'post_like': false,
      'reel_like': true,
      'post_comment': false,
      'reel_comment': true,
      'follow': false,
      'mention': false,
      'tag': true,
      'share': false,
      'push_enabled': false,
    });

    expect(preferences.hiddenChirpIds, ['chirp-a', 'chirp-b']);
    expect(preferences.notificationPreferences, {
      'post_like': false,
      'reel_like': true,
      'post_comment': false,
      'reel_comment': true,
      'follow': false,
      'mention': false,
      'tag': true,
      'share': false,
      'push_enabled': false,
    });

    await preferences.close();
    await preferences.init();

    expect(preferences.hiddenChirpIds, ['chirp-a', 'chirp-b']);
    expect(preferences.notificationPreferences, {
      'post_like': false,
      'reel_like': true,
      'post_comment': false,
      'reel_comment': true,
      'follow': false,
      'mention': false,
      'tag': true,
      'share': false,
      'push_enabled': false,
    });
  });
}
