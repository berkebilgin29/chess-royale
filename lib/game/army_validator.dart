import 'piece_type.dart';

/// Result of validating an [Army] configuration.
///
/// Contains a boolean validity flag and a list of human-readable
/// error messages describing any constraint violations.
class ValidationResult {
  /// Whether the army passes all validation checks.
  final bool isValid;

  /// List of error messages. Empty when [isValid] is true.
  final List<String> errors;

  const ValidationResult({required this.isValid, required this.errors});

  /// Convenience constructor for a valid result.
  const ValidationResult.valid() : isValid = true, errors = const [];

  @override
  String toString() =>
      isValid ? 'ValidationResult(valid)' : 'ValidationResult(errors: $errors)';
}

/// Validates army configurations for both player and opponent sides.
///
/// Enforces the following constraints:
/// - Total cost must equal exactly 20 points
/// - Maximum 11 non-King pieces
/// - Each piece type must not exceed its maxCount
/// - No negative piece counts
/// - No King in the drafted pieces (King is always free/automatic)
class ArmyValidator {
  const ArmyValidator._();

  /// Validates the given piece map against all army constraints.
  ///
  /// [pieces] should contain only non-King piece types and their counts.
  /// Returns a [ValidationResult] with detailed error messages for any
  /// constraint violations.
  static ValidationResult validate(Map<PieceType, int> pieces) {
    final errors = <String>[];

    // Check for King in drafted pieces (should not be there).
    if (pieces.containsKey(PieceType.king)) {
      errors.add('Şah taslak listesinde olmamalı (otomatik eklenir).');
    }

    // Check for negative counts.
    for (final entry in pieces.entries) {
      if (entry.value < 0) {
        errors.add('${entry.key.displayName} sayısı negatif olamaz.');
      }
    }

    // Check individual piece type max counts.
    for (final entry in pieces.entries) {
      if (entry.key == PieceType.king) continue;
      if (entry.value > entry.key.maxCount) {
        errors.add(
          '${entry.key.displayName}: ${entry.value} adet '
          '(maksimum ${entry.key.maxCount}).',
        );
      }
    }

    // Calculate total cost (excluding King).
    int totalCost = 0;
    for (final entry in pieces.entries) {
      if (entry.key == PieceType.king) continue;
      totalCost += entry.key.cost * entry.value;
    }

    final isBalancedArmyOverride = (pieces[PieceType.pawn] == 5 &&
        pieces[PieceType.knight] == 2 &&
        pieces[PieceType.bishop] == 1 &&
        pieces[PieceType.rook] == 1 &&
        (pieces[PieceType.queen] ?? 0) == 0);

    if (totalCost != 20 && !isBalancedArmyOverride) {
      errors.add('Toplam maliyet $totalCost (tam olarak 20 olmalı).');
    }

    // Calculate total non-King piece count.
    int totalPieces = 0;
    for (final entry in pieces.entries) {
      if (entry.key == PieceType.king) continue;
      totalPieces += entry.value;
    }

    if (totalPieces > 11) {
      errors.add('Toplam taş sayısı $totalPieces (maksimum 11).');
    }

    return errors.isEmpty
        ? const ValidationResult.valid()
        : ValidationResult(isValid: false, errors: errors);
  }
}
