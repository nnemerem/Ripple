import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/presentation/components/custom_emote_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundles the complete unique supplied emote pack', () {
    expect(customEmotes.length, 72);
    expect(customEmotes.map((emote) => emote.id).toSet(), hasLength(72));
    expect(customEmotes.every((emote) => emote.assetPath.startsWith('assets/emotes/')), isTrue);
  });

  test('all registered emotes have a bundled asset and round-trip shortcode', () async {
    for (final emote in customEmotes) {
      await rootBundle.load(emote.assetPath);
      expect(customEmoteFromShortcode(emote.shortcode), same(emote));
    }
  });

  test('uses a stable shortcode token for persisted chat text', () {
    final heart = customEmotes.singleWhere((emote) => emote.id == 'bookheart');
    expect(heart.shortcode, '[:bookheart:]');
    final owl = customEmotes.singleWhere((emote) => emote.id == 'owl-bounce');
    expect(owl.shortcode, '[:owl-bounce:]');
    expect(customEmoteFromShortcode(heart.shortcode), heart);
    expect(customEmoteFromShortcode(owl.shortcode), owl);
    expect(customEmoteFromShortcode('[:not-a-real-emote:]'), isNull);
    expect(customEmoteFromShortcode('bookheart'), isNull);
  });
}
