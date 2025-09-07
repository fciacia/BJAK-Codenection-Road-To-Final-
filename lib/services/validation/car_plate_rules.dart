// Structured definitions for Malaysian vehicle plate rules
class CarPlateSeries {
  static List<String> generateStateSeries(String prefix, String currentSeries) {
    List<String> series = [];
    final letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K', 'L', 'M', 'N', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'];

    print('\nGenerating series for $prefix (current: $currentSeries)');
    
    // Add single letter (always add just the prefix)
    series.add(prefix);
    
    // For double letters (e.g., AA, AB, etc)
    if (currentSeries.length >= 2) {
      for (String c in letters) {
        var doubleLetter = '$prefix$c';
        if (doubleLetter.compareTo(currentSeries) <= 0) {
          print('Adding double letter: $doubleLetter (comparing with $currentSeries)');
          series.add(doubleLetter);
        } else {
          print('Skipping double letter: $doubleLetter (beyond $currentSeries)');
        }
      }
    }
    
        // For triple letters (e.g., AAA, AAB, etc)
    if (currentSeries.length == 3) {
      // First handle the middle letter
      for (String c1 in letters) {
        var firstTwo = '$prefix$c1';
        // Only proceed if the first two letters are before or equal to current series
        if (firstTwo.compareTo(currentSeries.substring(0, 2)) <= 0) {
          for (String c2 in letters) {
            var combination = '$firstTwo$c2';
            // For combinations before current series, add all
            if (firstTwo.compareTo(currentSeries.substring(0, 2)) < 0) {
              series.add(combination);
              print('Adding $combination (before current series)');
            }
            // For current second letter, only add up to current third letter
            else if (c2.compareTo(currentSeries[2]) <= 0) {
              series.add(combination);
              print('Adding $combination (up to current series)');
            } else {
              print('Skipping $combination (beyond current series)');
            }
          }
        } else {
          print('Skipping second letter $c1 (beyond current series)');
        }
      }
    }
    
    return series;
    

  }

  static List<String> generateSarawakSeries(String prefix, String currentSeries) {
    List<String> series = [];
    final letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K', 'L', 'M', 'N', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'Y', 'Z'];
    
    // Parse current series
    String currentBase = currentSeries.replaceAll('_', '');
    
    // Add base prefix (QA, SA, etc.)
    series.add(prefix);
    
    // If current series has a second letter (e.g., QAB_M)
    if (currentBase.length >= 3) {
      String currentSecondLetter = currentBase[2];
      // Add only A and B combinations for the third letter
      for (String letter in ['A', 'B']) {
        if (letter.compareTo(currentSecondLetter) <= 0) {
          series.add('$prefix$letter');
        }
      }
    }
    
    // Handle underscore format for current series
    if (currentSeries.contains('_')) {
      String seriesPrefix = currentBase.substring(0, 3); // e.g., QAB from QAB_M
      String currentLetter = currentBase[currentBase.length - 1]; // Get the letter after underscore
      
      // Add all valid letters up to the current one
      for (String letter in letters) {
        if (letter.compareTo(currentLetter) <= 0) {
          series.add('$seriesPrefix$letter');
        }
      }
    }
    
    return series;
  }
}

final Map<String, Map<String, dynamic>> malaysiaPlatePrefixes = {
  // Normal State Series - Valid number range: 1-9999 for all states
  'A': {'state': 'Perak', 'currentSeries': 'APA', 'validPrefixes': CarPlateSeries.generateStateSeries('A', 'APA')},
  'B': {'state': 'Selangor', 'currentSeries': 'BSH', 'validPrefixes': CarPlateSeries.generateStateSeries('B', 'BSH')},
  'C': {'state': 'Pahang', 'currentSeries': 'CFD', 'validPrefixes': CarPlateSeries.generateStateSeries('C', 'CFD')},
  'D': {'state': 'Kelantan', 'currentSeries': 'DFJ', 'validPrefixes': CarPlateSeries.generateStateSeries('D', 'DFJ')},
  'F': {'state': 'Putrajaya', 'currentSeries': 'FG', 'validPrefixes': CarPlateSeries.generateStateSeries('F', 'FG')},
  'J': {'state': 'Johor', 'currentSeries': 'JYF', 'validPrefixes': CarPlateSeries.generateStateSeries('J', 'JYF')},
  'K': {'state': 'Kedah', 'currentSeries': 'KGB', 'validPrefixes': CarPlateSeries.generateStateSeries('K', 'KGB')},
  'KV': {'state': 'Langkawi', 'currentSeries': 'KVF', 'validPrefixes': CarPlateSeries.generateStateSeries('KV', 'KVF')},
  'L': {'state': 'Labuan', 'currentSeries': 'LH', 'validPrefixes': CarPlateSeries.generateStateSeries('L', 'LH')},
  'M': {'state': 'Malacca', 'currentSeries': 'MEB', 'validPrefixes': CarPlateSeries.generateStateSeries('M', 'MEB')},
  'N': {'state': 'Negeri Sembilan', 'currentSeries': 'NEG', 'validPrefixes': CarPlateSeries.generateStateSeries('N', 'NEG')},
  'P': {'state': 'Penang', 'currentSeries': 'PRT', 'validPrefixes': CarPlateSeries.generateStateSeries('P', 'PRT')},
  'R': {'state': 'Perlis', 'currentSeries': 'RBB', 'validPrefixes': CarPlateSeries.generateStateSeries('R', 'RBB')},
  'T': {'state': 'Terengganu', 'currentSeries': 'TDC', 'validPrefixes': CarPlateSeries.generateStateSeries('T', 'TDC')},
  'V': {'state': 'Kuala Lumpur', 'currentSeries': 'VPQ', 'validPrefixes': CarPlateSeries.generateStateSeries('V', 'VPQ')},
  'W': {'state': 'Kuala Lumpur', 'currentSeries': 'WD_F', 'validPrefixes': CarPlateSeries.generateSarawakSeries('W', 'WD_F')},
  
  // Sarawak Series - Using underscore format (QA_A to QA_Z)
  'QA': {'state': 'Kuching', 'currentSeries': 'QAB_M', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QA', 'QAB_M')},
  'QB': {'state': 'Sri Aman', 'currentSeries': 'QBH', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QB', 'QBH')},
  'QC': {'state': 'Kota Samarahan', 'currentSeries': 'QCU', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QC', 'QCU')},
  'QD': {'state': 'Bintulu', 'currentSeries': 'QDC', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QD', 'QDC')},
  'QK': {'state': 'Kuching', 'currentSeries': 'QKY', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QK', 'QKY')},
  'QL': {'state': 'Limbang', 'currentSeries': 'QLF', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QL', 'QLF')},
  'QM': {'state': 'Miri', 'currentSeries': 'QM_S', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QM', 'QM_S')},
  'QP': {'state': 'Kapit', 'currentSeries': 'QPD', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QP', 'QPD')},
  'QR': {'state': 'Sarikei', 'currentSeries': 'QRV', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QR', 'QRV')},
  'QS': {'state': 'Sibu', 'currentSeries': 'QS_W', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QS', 'QS_W')},
  'QT': {'state': 'Bintulu', 'currentSeries': 'QTY', 'validPrefixes': CarPlateSeries.generateSarawakSeries('QT', 'QTY')},
  
  // Sabah Series
  'SA': {'state': 'Kota Kinabalu', 'currentSeries': 'SAC_F', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SA', 'SAC_F')},
  'SB': {'state': 'Beaufort', 'currentSeries': 'SB_J', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SB', 'SB_J')},
  'SD': {'state': 'Lahad Datu', 'currentSeries': 'SD_Y', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SD', 'SD_Y')},
  'SJ': {'state': 'Kota Kinabalu', 'currentSeries': 'SJM', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SJ', 'SJM')},
  'SK': {'state': 'Kudat', 'currentSeries': 'SK_G', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SK', 'SK_G')},
  'SM': {'state': 'Sandakan', 'currentSeries': 'SMT', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SM', 'SMT')},
  'SS': {'state': 'Sandakan', 'currentSeries': 'SSA_A', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SS', 'SSA_A')},
  'ST': {'state': 'Tawau', 'currentSeries': 'STA_A', 'validPrefixes': CarPlateSeries.generateSarawakSeries('ST', 'STA_A')},
  'SU': {'state': 'Keningau', 'currentSeries': 'SU_N', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SU', 'SU_N')},
  'SW': {'state': 'Tawau', 'currentSeries': 'SWP', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SW', 'SWP')},
  'SY': {'state': 'Kota Kinabalu', 'currentSeries': 'SYY', 'validPrefixes': CarPlateSeries.generateSarawakSeries('SY', 'SYY')},


};

// Special series plates with number ranges
const List<Map<String, dynamic>> specialSeriesPlates = [
  {'series': '1M4U', 'range': 9999},
  {'series': 'A1M', 'range': 1000},
  {'series': 'XXVIASEAN', 'range': 100},
  {'series': 'MALAYSIA', 'range': 9999},
  {'series': 'PUTRAJAYA', 'range': 9999},
  {'series': 'G1M', 'range': 9999},
  {'series': 'G1G', 'range': 999},
  {'series': 'EV', 'range': 9999},
  {'series': 'FFF', 'range': 9999},
  {'series': 'G', 'range': 9999},
  {'series': 'GG', 'range': 9999},
  {'series': 'G1G', 'range': 999},
  {'series': 'GT', 'range': 9999},
  {'series': 'GTR', 'range': 1000},
  {'series': 'G1M', 'range': 9999},
  {'series': 'GOLD', 'range': 9999},
  {'series': 'GP', 'range': 9999},
  {'series': 'IQ', 'range': 999},
  {'series': 'JAGUH', 'range': 9999},
  {'series': 'KRISS', 'range': 9999},
  {'series': 'K1M', 'range': 100},
  {'series': 'LOTUS', 'range': 9999},
  {'series': 'MADANI', 'range': 9999},
  {'series': 'NAZA', 'range': 9999},
  {'series': 'NAAM', 'range': 9999},
  {'series': 'NBOS', 'range': 9999},
  {'series': 'PERFECT', 'range': 100},
  {'series': 'PROTON', 'range': 9999},
  {'series': 'PERODUA', 'range': 9999},
  {'series': 'PETRA', 'range': 9999},
  {'series': 'Q', 'range': 9999},
  {'series': 'QQ', 'range': 9999},
  {'series': 'RAPID', 'range': 9999},
  {'series': 'RIMAU', 'range': 9999},
  {'series': 'SAS', 'range': 9999},
  {'series': 'SAM', 'range': 9999},
  {'series': 'SIS', 'range': 9999},
  {'series': 'SMS', 'range': 9999},
  {'series': 'SUKOM', 'range': 9999},
  {'series': 'TTB', 'range': 9999},
  {'series': 'T1M', 'range': 1000},
  {'series': 'U', 'range': 9999},
  {'series': 'UU', 'range': 9999},
  {'series': 'UUU', 'range': 9999},
  {'series': 'US', 'range': 1000},
  {'series': 'UP', 'range': 999},
  {'series': 'UA', 'range': 9999},
  {'series': 'UT', 'range': 9999},
  {'series': 'UMT', 'range': 9999},
  {'series': 'UM', 'range': 9999},
  {'series': 'UNIMAS', 'range': 9999},
  {'series': 'UNISZA', 'range': 9999},
  {'series': 'UTM', 'range': 9999},
  {'series': 'UTEM', 'range': 9999},
  {'series': 'UKM', 'range': 9999},
  {'series': 'UUM', 'range': 9999},
  {'series': 'USM', 'range': 9999},
  {'series': 'UiTM', 'range': 9999},
  {'series': 'UPM', 'range': 9999},
  {'series': 'UTHM', 'range': 9999},
  {'series': 'IIUM', 'range': 9999},
  {'series': 'UMK', 'range': 9999},
  {'series': 'UR', 'range': 9999},
  {'series': 'UC', 'range': 9999},
  {'series': 'UG', 'range': 9999},
  {'series': 'UN', 'range': 9999},
  {'series': 'UQ', 'range': 9999},
  {'series': 'VIP', 'range': 9999},
  {'series': 'VIPS', 'range': 9999},
  {'series': 'X', 'range': 9999},
  {'series': 'XX', 'range': 9999},
  {'series': 'Y', 'range': 9999},
  {'series': 'YY', 'range': 9999},
  {'series': 'YA', 'range': 9999},
  {'series': 'YC', 'range': 9999},
];

// Validation rules
const plateFormatRules = {
  'standardFormat': r'^[A-Z]{1,3}\d{1,4}[A-Z]?$', // Basic format for standard plates, with optional suffix letter
  // Strict format for Sarawak/Sabah plates:
  // QA1-QA9999: Basic format
  // QA1A-QA9999Z: Basic format with single letter suffix
  // QAA1-QAA9999: Three letter format (only QAA and QAB series)
  // QAA1A-QAA9999Z: Three letter format with single letter suffix
  'sarawakFormat': r'(?-i)^Q[A-Z](?:\d{1,4}[A-Z]?|(?:A|B)\d{1,4}[A-Z]?)$',
  'sabahFormat': r'(?-i)^S[A-Z](?:\d{1,4}[A-Z]?|(?:A|B)\d{1,4}[A-Z]?)$',
  'specialFormat': r'^(?:[A-Z0-9]{1,8}\d{1,4}|G\d{1,4}G|MALAYSIA\d{1,4}|PUTRAJAYA\d{1,4}|XXVIASEAN\d{1,3})$',
  'statePrefix': r'^[A-Z]{1,3}', // To extract state prefix
  'numberRange': {
    'standard': {'min': 1, 'max': 9999},
    'special': {'default': 9999} // Default max number for special series
  }
};
