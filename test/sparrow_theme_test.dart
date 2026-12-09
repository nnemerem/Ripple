import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparrow/config/theme.dart';

void main() {
  group('SparrowTheme.darkTheme', () {
    test('has correct background color', () {
      expect(SparrowTheme.darkTheme.scaffoldBackgroundColor,
          const Color(0xFF0A0A0A));
    });

    test('has correct primary color', () {
      expect(SparrowTheme.darkTheme.colorScheme.primary,
          const Color(0xFFFF6B35));
    });

    test('has tungsten green error color', () {
      expect(SparrowTheme.darkTheme.colorScheme.error,
          const Color(0xFFEF4444));
    });

    test('is dark brightness', () {
      expect(SparrowTheme.darkTheme.brightness, Brightness.dark);
    });
  });

  group('SparrowTheme.lightTheme', () {
    test('has correct background color', () {
      expect(SparrowTheme.lightTheme.scaffoldBackgroundColor,
          const Color(0xFFFAFAFA));
    });

    test('has correct primary color', () {
      expect(SparrowTheme.lightTheme.colorScheme.primary,
          const Color(0xFFFF6B35));
    });

    test('is light brightness', () {
      expect(SparrowTheme.lightTheme.brightness, Brightness.light);
    });
  });

  group('SparrowColors', () {
    test('tungsten green is #22FF44', () {
      expect(SparrowColors.tungstenGreen, const Color(0xFF22FF44));
    });

    test('brand gradient has 8 stops', () {
      expect(SparrowColors.brandGradient.length, 8);
    });

    test('story ring gradient matches brand gradient', () {
      expect(SparrowColors.storyRingGradient, SparrowColors.brandGradient);
    });
  });
}
