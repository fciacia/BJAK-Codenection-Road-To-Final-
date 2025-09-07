
import 'car_plate_rules.dart';

class PlateValidationResult {
  final bool isValid;
  final String? state;
  final String? type;  // 'standard' or 'special'
  final String? message;
  final String? series;

  PlateValidationResult({
    required this.isValid,
    this.state,
    this.type,
    this.message,
    this.series,
  });
}

class CarPlateValidator {
  // Strict format definitions for Sarawak/Sabah plates
  static final RegExp sarawakBasicFormat = RegExp(r'^Q[A-Z]\d{1,4}[A-Z]?$', multiLine: false, caseSensitive: true);  // QA1234 or QA1234T
  // These are now handled by explicit checks in the validation logic
  
  static final RegExp standardFormatRegex = RegExp(plateFormatRules['standardFormat'] as String);
  static final RegExp specialFormatRegex = RegExp(plateFormatRules['specialFormat'] as String);

  static PlateValidationResult validate(String plate) {
    // First check for invalid characters
    if (!RegExp(r'^[A-Z0-9 ]*$').hasMatch(plate.toUpperCase())) {
      return PlateValidationResult(
        isValid: false,
        message: 'Plate number can only contain letters, numbers and spaces',
      );
    }

    // Remove all spaces and convert to uppercase
    final cleanPlate = plate.replaceAll(' ', '').toUpperCase();
    
    print('Validating plate: $cleanPlate');

    // Check for empty plate
    if (cleanPlate.isEmpty) {
      return PlateValidationResult(
        isValid: false,
        message: 'Please enter a plate number',
      );
    }

    // Check for invalid characters like ? or other special characters
    if (!RegExp(r'^[A-Z0-9]+$').hasMatch(cleanPlate)) {
      return PlateValidationResult(
        isValid: false,
        message: 'Invalid characters in plate number',
      );
    }

    // Extract number from plate
    final numberMatch = RegExp(r'\d+').firstMatch(cleanPlate);
    if (numberMatch == null) {
      return PlateValidationResult(
        isValid: false,
        message: 'No number found in plate',
      );
    }
    final number = int.parse(numberMatch.group(0)!);

    // Extract letter sequence from plate
    final letters = cleanPlate.substring(0, cleanPlate.indexOf(number.toString()));

    // Check if it's a special series plate
    for (var special in specialSeriesPlates) {
      final series = special['series'] as String;
      if (cleanPlate.startsWith(series)) {
        // Check number range for special series
        final maxNumber = special['range'] as int;
        if (number < 1 || number > maxNumber) {
          return PlateValidationResult(
            isValid: false,
            type: 'special',
            series: series,
            message: 'Number must be between 1 and $maxNumber',
          );
        }
        return PlateValidationResult(
          isValid: true,
          type: 'special',
          series: series,
        );
      }
    }

    // Try to find state info by checking from most specific to least specific prefix
    Map<String, dynamic>? stateInfo;
    if (letters.length >= 3 && malaysiaPlatePrefixes.containsKey(letters.substring(0, 3))) {
      stateInfo = malaysiaPlatePrefixes[letters.substring(0, 3)];
    } else if (letters.length >= 2 && malaysiaPlatePrefixes.containsKey(letters.substring(0, 2))) {
      stateInfo = malaysiaPlatePrefixes[letters.substring(0, 2)];
    } else if (letters.isNotEmpty && malaysiaPlatePrefixes.containsKey(letters[0])) {
      stateInfo = malaysiaPlatePrefixes[letters[0]];
    }

    // If no state info found, return unknown prefix error
    if (stateInfo == null) {
      return PlateValidationResult(
        isValid: false,
        message: 'Unknown state prefix',
      );
    }

    // Special handling for Sarawak/Sabah plates
    if (cleanPlate.startsWith('Q') || cleanPlate.startsWith('S')) {
      final isQSeries = cleanPlate.startsWith('Q');

      final validFormat = isQSeries ? 
        RegExp(plateFormatRules['sarawakFormat'] as String) : 
        RegExp(plateFormatRules['sabahFormat'] as String);

      // Check if it's a valid format first
      // First check for QAA, QAB, SAA, SAB series before other validation
      if (cleanPlate.length >= 3 && cleanPlate[1] == 'A') {
        final thirdLetter = cleanPlate[2];
        if (thirdLetter != 'A' && thirdLetter != 'B') {
          return PlateValidationResult(
            isValid: false,
            message: isQSeries ? 'Only QAA and QAB series are allowed' : 'Only SAA and SAB series are allowed',
          );
        }
      }
      
      if (!validFormat.hasMatch(cleanPlate)) {
        return PlateValidationResult(
          isValid: false,
          message: isQSeries ? 'Invalid Sarawak plate format' : 'Invalid Sabah plate format',
        );
      }

      // Extract number and what comes after
      final numberMatch = RegExp(r'\d{1,4}').firstMatch(cleanPlate);
      if (numberMatch != null) {
        // Check what comes after the number
        final afterNumber = cleanPlate.substring(numberMatch.end);
        if (afterNumber.length > 1) {
          return PlateValidationResult(
            isValid: false,
            message: 'Only one letter allowed after the number',
          );
        }

        // Check number range
        final number = int.parse(numberMatch.group(0)!);
        if (number < 1 || number > 9999) {
          return PlateValidationResult(
            isValid: false,
            message: 'Number must be between 1 and 9999',
          );
        }
      }

      // If all checks pass, it's a valid Sarawak/Sabah plate
      return PlateValidationResult(
        isValid: true,
        state: isQSeries ? 'Sarawak' : 'Sabah',
        type: 'standard',
      );
    } else if (!standardFormatRegex.hasMatch(cleanPlate)) {
      return PlateValidationResult(
        isValid: false,
        message: 'Invalid plate format',
      );
    }

    final currentSeries = stateInfo['currentSeries'] as String;

    // Check if the sequence is beyond the current series
    if (letters.length > currentSeries.length) {
      return PlateValidationResult(
        isValid: false,
        state: stateInfo['state'] as String,
        type: 'standard',
        message: 'Invalid prefix length',
      );
    }

    // For same length sequences, compare alphabetically
    if (letters.length == currentSeries.length && letters.compareTo(currentSeries) > 0) {
      return PlateValidationResult(
        isValid: false,
        state: stateInfo['state'] as String,
        type: 'standard',
        message: 'This series is not yet available',
      );
    }

    // Verify it's in the valid prefixes list
    final validPrefixes = (stateInfo['validPrefixes'] as List<dynamic>).cast<String>();
    print('Valid prefixes: $validPrefixes');
    
    if (!validPrefixes.contains(letters)) {
      return PlateValidationResult(
        isValid: false,
        state: stateInfo['state'] as String,
        type: 'standard',
        message: 'This series is not yet available',
      );
    }

    // Check number range for standard plates
    final numberRange = (plateFormatRules['numberRange'] as Map<String, dynamic>)['standard'] as Map<String, dynamic>;
    if (number < (numberRange['min'] as int) || number > (numberRange['max'] as int)) {
      return PlateValidationResult(
        isValid: false,
        state: stateInfo['state'],
        type: 'standard',
        message: 'Number must be between 1 and 9999',
      );
    }

    // All validation passed
    return PlateValidationResult(
      isValid: true,
      state: stateInfo['state'] as String,
      type: 'standard',
    );

}
}
