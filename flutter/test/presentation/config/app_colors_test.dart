import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppColors', () {
    test('exposes core palette constants', () {
      expect(AppColors.white, const Color(0xFFFFFFFF));
      expect(AppColors.black, const Color(0xFF000000));
      expect(AppColors.cyan, const Color(0xFF00F0F0));
      expect(AppColors.textColor, const Color(0xFF343A40));
      expect(AppColors.lightGrey, const Color(0xFFf2f2f2));
      expect(AppColors.red, const Color(0xFFD90429));
      expect(AppColors.green, const Color(0xFF21BF73));
      expect(AppColors.blue, const Color(0xFF0063F5));
      expect(AppColors.transparent, Colors.transparent);
      expect(AppColors.yellow, Colors.yellow);
    });

    test('outlinedText creates shadows around text', () {
      final shadows = AppColors.outlinedText(
        strokeWidth: 1,
        strokeColor: Colors.red,
        precision: 2,
      );

      expect(shadows, isNotEmpty);
      expect(shadows.every((shadow) => shadow.color == Colors.red), isTrue);
    });

    test('getShade lightens and darkens colors', () {
      final lighter = AppColors.getShade(Colors.blue, value: 0.2);
      final darker = AppColors.getShade(
        Colors.blue,
        darker: true,
        value: 0.2,
      );

      expect(lighter, isNot(equals(Colors.blue)));
      expect(darker, isNot(equals(Colors.blue)));
    });

    test('hexToColor parses rgb and rgba colors', () {
      expect(hexToColor('#ffffff'), const Color(0xFFFFFFFF));
      expect(hexToColor('#11223344'), const Color(0x11223344));
    });
  });
}
