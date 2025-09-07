import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/validation/car_plate_validator.dart';
import 'package:frontend/services/validation/car_plate_rules.dart';

void main() {
  group('CarPlateValidator', () {
    late List<String> perakPrefixes;

    setUp(() {
      perakPrefixes = (malaysiaPlatePrefixes['A']!['validPrefixes'] as List<dynamic>).cast<String>();
    });

    test('should reject prefixes after current series', () {
      // Current series for Perak is APA
      print('\nValid prefixes for A (Perak): $perakPrefixes');

      // Test cases for series after APA
      var invalidSeriesTests = [
        'APC1', 'APB213', 'APD1234', 'APE5678', 'APZ9999',
        'AQA1234', 'ARA1234', 'ASA1234', 'AZZ9999'
      ];

      for (var plate in invalidSeriesTests) {
        var result = CarPlateValidator.validate(plate);
        expect(result.isValid, false, 
          reason: '$plate should be invalid as it comes after APA');
        expect(result.message, contains('series is not yet available'),
          reason: '$plate should be rejected as future series');

        var prefix = plate.substring(0, 3);
        expect(perakPrefixes.contains(prefix), false,
          reason: '$prefix should not be in valid prefixes');
      }

      // Verify current and historical series are still valid
      var validSeriesTests = [
        'A1', 'AA1', 'AB123', 'AC1234',
        'APA1', 'APA123', 'APA1234'
      ];

      for (var plate in validSeriesTests) {
        var result = CarPlateValidator.validate(plate);
        expect(result.isValid, true,
          reason: '$plate should be valid as it is current or historical series');
      }
    });

    test('should accept valid current series', () {
      var result = CarPlateValidator.validate('APA1234');
      expect(result.isValid, true, reason: 'Current series APA1234 should be valid');
    });

    test('should accept valid historical series', () {
      var result = CarPlateValidator.validate('AA1234');
      expect(result.isValid, true, reason: 'Historical series AA1234 should be valid');
    });

    test('should reject invalid number format', () {
      var result = CarPlateValidator.validate('APA12345');
      expect(result.isValid, false);
      expect(result.message, contains('Invalid plate format'));
    });
    
    test('should reject QAC series', () {
      var result = CarPlateValidator.validate('QAC123');
      expect(result.isValid, false);
      expect(result.message, contains('Only QAA and QAB series are allowed'));
    });

    test('should reject multiple letters after numbers', () {
      var result = CarPlateValidator.validate('QA1224DDDDD');
      expect(result.isValid, false);
      expect(result.message, contains('Only one letter allowed after the number'));
    });

    test('should reject SAC series', () {
      var result = CarPlateValidator.validate('SAC123');
      expect(result.isValid, false);
      expect(result.message, contains('Only SAA and SAB series are allowed'));
    });

    test('should accept valid Sarawak/Sabah plates', () {
      var validPlates = [
        'QAA1234', 'QAA1234A', 'QAB1234', 'QAB1234B',
        'SAA1234', 'SAA1234A', 'SAB1234', 'SAB1234B',
      ];
      for (var plate in validPlates) {
        var result = CarPlateValidator.validate(plate);
        expect(result.isValid, true,
          reason: '$plate should be valid');
      }
    });
  });
}
