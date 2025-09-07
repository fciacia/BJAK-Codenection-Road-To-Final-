class CarValidationResult {
  final bool isValid;
  final String? suggestion;
  final ValidationStatus status;
  final String? message;
  final List<TypoCorrection>? typoCorrections;

  const CarValidationResult({
    required this.isValid,
    this.suggestion,
    required this.status,
    this.message,
    this.typoCorrections,
  });
}

class TypoCorrection {
  final int start;
  final int end;
  final String original;
  final String correction;
  final String explanation;

  const TypoCorrection({
    required this.start,
    required this.end,
    required this.original,
    required this.correction,
    required this.explanation,
  });
}

enum ValidationStatus {
  valid,
  fixable,
  invalid,
}

class CarBrandModel {
  final String brand;
  final List<String> models;
  final List<String>? aliases;

  const CarBrandModel({
    required this.brand,
    required this.models,
    this.aliases,
  });
}
