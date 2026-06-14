import 'package:flutter_test/flutter_test.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/army_validator.dart';

void main() {
  group('ArmyValidator Tests', () {
    test('Balanced Army preset is valid (Special Override)', () {
      final pieces = {
        PieceType.pawn: 5,
        PieceType.knight: 2,
        PieceType.bishop: 1,
        PieceType.rook: 1,
        PieceType.queen: 0,
      };
      final result = ArmyValidator.validate(pieces);
      expect(result.isValid, isTrue, reason: result.errors.toString());
    });

    test('Queen Rush preset is valid (20 cost)', () {
      final pieces = {
        PieceType.pawn: 2, // 2 * 1 = 2
        PieceType.queen: 2, // 2 * 9 = 18
      };
      final result = ArmyValidator.validate(pieces);
      expect(result.isValid, isTrue, reason: result.errors.toString());
    });

    test('Invalid army under budget is rejected', () {
      final pieces = {
        PieceType.pawn: 4, // 4 cost
      };
      final result = ArmyValidator.validate(pieces);
      expect(result.isValid, isFalse);
      expect(result.errors.first, contains('Toplam maliyet'));
    });

    test('Invalid army exceeding piece count is rejected', () {
      final pieces = {
        PieceType.pawn: 9,
        PieceType.knight: 2,
        PieceType.bishop: 2,
      };
      final result = ArmyValidator.validate(pieces);
      expect(result.isValid, isFalse);
      expect(result.errors.any((e) => e.contains('Toplam taş sayısı')), isTrue);
    });
  });
}
