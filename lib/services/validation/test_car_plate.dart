import 'package:flutter_test/flutter_test.dart';
import 'car_plate_validator.dart';

void main() {
  group('CarPlateValidator tests', () {
    test('should reject invalid prefix sequences', () {
      // Test invalid prefix for Perak (A)
      expect(CarPlateValidator.validate('APC1').isValid, false);
      expect(CarPlateValidator.validate('ABC123').isValid, false);
      expect(CarPlateValidator.validate('AZZ1234').isValid, false);
      
      // Valid prefixes for comparison
      expect(CarPlateValidator.validate('APA1234').isValid, true);
      expect(CarPlateValidator.validate('AA123').isValid, true);
    });

    test('should validate number ranges', () {
      expect(CarPlateValidator.validate('A0').isValid, false); // Below min
      expect(CarPlateValidator.validate('A10000').isValid, false); // Above max
      expect(CarPlateValidator.validate('A1').isValid, true);
      expect(CarPlateValidator.validate('A9999').isValid, true);
    });

    test('should validate special series plates', () {
      expect(CarPlateValidator.validate('G1M100').isValid, true);
      expect(CarPlateValidator.validate('G1M1000').isValid, false); // Above max range
      expect(CarPlateValidator.validate('VIP1234').isValid, true);
      expect(CarPlateValidator.validate('VVIP1234').isValid, false); // Not a valid special series
    });

    test('should validate Sarawak plates', () {
      expect(CarPlateValidator.validate('QA_A1234').isValid, true);
      expect(CarPlateValidator.validate('QK1234').isValid, true);
      expect(CarPlateValidator.validate('QZ1234').isValid, false); // Invalid Sarawak prefix
    });

    test('should validate Sabah plates', () {
      expect(CarPlateValidator.validate('SA_A1234').isValid, true);
      expect(CarPlateValidator.validate('SJ1234').isValid, true);
      expect(CarPlateValidator.validate('SZ1234').isValid, false); // Invalid Sabah prefix
    });
  });
}
