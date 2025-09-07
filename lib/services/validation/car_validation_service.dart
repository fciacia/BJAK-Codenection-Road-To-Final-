import 'dart:convert';
import 'package:flutter/services.dart';
import 'car_validation_models.dart';
import 'car_plate_validator.dart';

class CarValidationService {
  static List<CarBrandModel> _brands = [];
  static Map<String, String> _characterMappings = {};
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    final String jsonString = await rootBundle.loadString('assets/data/car_brands.json');
    final Map<String, dynamic> data = json.decode(jsonString);
    
    _brands = (data['brands'] as List)
        .map((brand) => CarBrandModel(
              brand: brand['brand'],
              models: List<String>.from(brand['models']),
              aliases: brand['aliases'] != null
                  ? List<String>.from(brand['aliases'])
                  : null,
            ))
        .toList();

    _characterMappings = Map<String, String>.from(data['characterMappings']);
    _isInitialized = true;
  }

  static String _normalizeText(String input) {
    String normalized = input.toUpperCase();
    _characterMappings.forEach((key, value) {
      normalized = normalized.replaceAll(key, value);
    });
    return normalized;
  }

  static CarValidationResult validateBrand(String input) {
    if (input.isEmpty) {
      return CarValidationResult(
        isValid: false,
        status: ValidationStatus.invalid,
        message: 'Brand cannot be empty',
      );
    }

    final normalizedInput = _normalizeText(input);

    // Exact match
    final exactMatch = _brands.where((b) => 
      b.brand.toUpperCase() == normalizedInput ||
      (b.aliases?.contains(normalizedInput) ?? false)
    ).toList();

    if (exactMatch.isNotEmpty) {
      return CarValidationResult(
        isValid: true,
        status: ValidationStatus.valid,
      );
    }

    // Partial match
    final partialMatches = _brands.where((b) {
      final brandName = b.brand.toUpperCase();
      return brandName.contains(normalizedInput) ||
          normalizedInput.contains(brandName) ||
          (b.aliases?.any((a) => a.contains(normalizedInput) || 
                                normalizedInput.contains(a)) ?? false);
    }).toList();

    if (partialMatches.isNotEmpty) {
      return CarValidationResult(
        isValid: false,
        status: ValidationStatus.fixable,
        suggestion: partialMatches.first.brand,
        message: 'Did you mean ${partialMatches.first.brand}?',
      );
    }

    return CarValidationResult(
      isValid: false,
      status: ValidationStatus.invalid,
      message: 'Invalid car brand',
    );
  }

  static CarValidationResult validateModel(String brand, String model) {
    if (model.isEmpty) {
      return CarValidationResult(
        isValid: false,
        status: ValidationStatus.invalid,
        message: 'Model cannot be empty',
      );
    }

    final normalizedModel = _normalizeText(model);
    final brandData = _brands.firstWhere(
      (b) => b.brand.toUpperCase() == brand.toUpperCase() ||
             (b.aliases?.contains(brand.toUpperCase()) ?? false),
      orElse: () => CarBrandModel(brand: '', models: []),
    );

    if (brandData.brand.isEmpty) {
      return CarValidationResult(
        isValid: false,
        status: ValidationStatus.invalid,
        message: 'Please select a valid brand first',
      );
    }

    // Exact match
    final exactMatch = brandData.models
        .where((m) => m.toUpperCase() == normalizedModel)
        .toList();

    if (exactMatch.isNotEmpty) {
      return CarValidationResult(
        isValid: true,
        status: ValidationStatus.valid,
      );
    }

    // Partial match
    final partialMatches = brandData.models
        .where((m) => m.toUpperCase().contains(normalizedModel) ||
                     normalizedModel.contains(m.toUpperCase()))
        .toList();

    if (partialMatches.isNotEmpty) {
      return CarValidationResult(
        isValid: false,
        status: ValidationStatus.fixable,
        suggestion: partialMatches.first,
        message: 'Did you mean ${partialMatches.first}?',
      );
    }

    return CarValidationResult(
      isValid: false,
      status: ValidationStatus.invalid,
      message: 'Invalid model for ${brandData.brand}',
    );
  }

  static CarValidationResult validatePlate(String plate) {
    if (plate.isEmpty) {
      return CarValidationResult(
        isValid: false,
        status: ValidationStatus.invalid,
        message: 'Plate number cannot be empty',
      );
    }

    String normalizedPlate = plate.replaceAll(' ', '').toUpperCase();
    final validationResult = CarPlateValidator.validate(normalizedPlate);
    
    if (validationResult.isValid) {
      return CarValidationResult(
        isValid: true,
        status: ValidationStatus.valid,
      );
    }

    return CarValidationResult(
      isValid: false,
      status: ValidationStatus.invalid,
      message: validationResult.message ?? 'Invalid plate number. Please enter a valid Malaysian registration number.',
    );
  }
}
