import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/config/animated_emoji.dart';

void main() {
  group('AnimatedEmojiRegistry.byGlyph', () {
    test('returns registered emoji for known glyph', () {
      final emoji = AnimatedEmojiRegistry.byGlyph('❤️');
      expect(emoji, isNotNull);
      expect(emoji!.glyph, '❤️');
    });

    test('returns null for unknown glyph', () {
      expect(AnimatedEmojiRegistry.byGlyph('not-an-emoji'), isNull);
    });
  });

  group('AnimatedEmojiRegistry.has', () {
    test('returns true for registered glyph', () {
      expect(AnimatedEmojiRegistry.has('❤️'), isTrue);
    });

    test('returns false for unregistered glyph', () {
      expect(AnimatedEmojiRegistry.has('not-an-emoji'), isFalse);
    });
  });

  group('AnimatedEmojiRegistry.all', () {
    test('includes the complete Microsoft emoji and skin-tone catalogue', () {
      expect(AnimatedEmojiRegistry.all.length, greaterThan(2000));
      expect(
        AnimatedEmojiRegistry.all.every((emoji) => emoji.staticAssetPath != null),
        isTrue,
      );
      expect(AnimatedEmojiRegistry.byGlyph('👼🏻'), isNotNull);
      expect(AnimatedEmojiRegistry.byGlyph('👼🏿'), isNotNull);
    });

    test('includes the supplied animated subset', () {
      expect(
        AnimatedEmojiRegistry.all.where((emoji) => emoji.assetPath != null).length,
        greaterThan(1000),
      );
    });

    test('contains the core reaction set', () {
      final glyphs = AnimatedEmojiRegistry.all.map((e) => e.glyph).toSet();
      expect(glyphs, contains('❤️'));
      expect(glyphs, contains('😂'));
      expect(glyphs, contains('🔥'));
    });
  });

  testWidgets('Microsoft emoji fallback receives repeating motion', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: AnimatedEmojiInline(glyph: '❤️')),
        ),
      ),
    );
    final before = tester.widget<Transform>(find.byType(Transform).first).transform;
    await tester.pump(const Duration(milliseconds: 250));
    final after = tester.widget<Transform>(find.byType(Transform).first).transform;
    expect(after, isNot(equals(before)));
  });

  group('buildAnimatedEmojiSpans', () {
    test('replaces registered glyphs while preserving surrounding text', () {
      final spans = buildAnimatedEmojiSpans('hi ❤️ there', style: null);
      expect(spans, hasLength(3));
      expect((spans[0] as TextSpan).text, 'hi ');
      expect(spans[1], isA<WidgetSpan>());
      expect((spans[2] as TextSpan).text, ' there');
    });

    test('leaves unsupported emoji and normal text untouched', () {
      final spans = buildAnimatedEmojiSpans('plain text and not-an-emoji', style: null);
      expect(spans, hasLength(1));
      expect((spans.single as TextSpan).text, 'plain text and not-an-emoji');
    });
  });

  group('AnimatedEmoji.resolve', () {
    test('prefers local assetPath over cdnUrl when source is local', () {
      final emoji = AnimatedEmoji(
        glyph: '❤️',
        assetPath: 'assets/emotes/animated emoji/emoji-animated/assets/Red heart/animated/red_heart_animated.png',
        cdnUrl: 'https://cdn.sparrow.app/animated_emojis/red_heart.webp',
      );
      expect(
        emoji.resolve(source: AnimatedEmojiSource.local),
        'assets/emotes/animated emoji/emoji-animated/assets/Red heart/animated/red_heart_animated.png',
      );
    });

    test('prefers cdnUrl when source is cdn', () {
      final emoji = AnimatedEmoji(
        glyph: '❤️',
        assetPath: 'assets/emotes/animated emoji/emoji-animated/assets/Red heart/animated/red_heart_animated.png',
        cdnUrl: 'https://cdn.sparrow.app/animated_emojis/red_heart.webp',
      );
      expect(
        emoji.resolve(source: AnimatedEmojiSource.cdn),
        'https://cdn.sparrow.app/animated_emojis/red_heart.webp',
      );
    });

    test('returns a cached CDN path when a base URL is configured', () {
      final emoji = AnimatedEmoji(
        glyph: '❤️',
        assetPath:
            'assets/emotes/animated emoji/emoji-animated/assets/Red heart/animated/red_heart_animated.png',
      );
      expect(
        emoji.resolve(
          source: AnimatedEmojiSource.cdn,
          cdnBaseUrl: 'https://cdn.example.test/microsoft-emojis/',
        ),
        'https://cdn.example.test/microsoft-emojis/emoji-animated/assets/Red%20heart/animated/red_heart_animated.png',
      );
    });

    test('returns null when no asset is available', () {
      final emoji = AnimatedEmoji(glyph: 'not-an-emoji');
      expect(emoji.resolve(), isNull);
    });
  });
}
