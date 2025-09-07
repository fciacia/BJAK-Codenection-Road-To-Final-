import 'dart:async';
import 'models.dart';

class MockApi {
  static Future<List<Insurer>> fetchInsurers() async {
    await Future.delayed(const Duration(milliseconds: 400));
    final axaPlans = [
      Plan(id: 'axa-basic', name: 'AXA Basic', coverageType: 'Third Party', pricePerYear: 650, tags: const ['Best Value']),
      Plan(id: 'axa-plus', name: 'AXA Plus', coverageType: 'Comprehensive', pricePerYear: 980, tags: const ['Most Popular']),
    ];
    final etiqaPlans = [
      Plan(id: 'etiqa-standard', name: 'Etiqa Standard', coverageType: 'Comprehensive', pricePerYear: 920),
      Plan(id: 'etiqa-premium', name: 'Etiqa Premium', coverageType: 'Comprehensive', pricePerYear: 1150),
    ];
    return [
      Insurer(id: 'axa', name: 'AXA', logoAsset: 'assets/images/insurer_logos/axa.png', plans: axaPlans),
      Insurer(id: 'etiqa', name: 'Etiqa', logoAsset: 'assets/images/insurer_logos/etiqa.png', plans: etiqaPlans),
    ];
  }

  static Future<Quote> getQuickQuote(String plate, String ic) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final insurers = await fetchInsurers();
    final plans = insurers.expand((i) => i.plans).toList();
    return Quote(plate: plate, ic: ic, suggestedPlans: plans);
  }

  static Future<Policy> fetchCurrentPolicy() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Policy(
      policyNo: 'POL123456',
      insurerName: 'AXA',
      plate: 'ABC1234',
      ownerName: 'Jane Doe',
      expiryDate: DateTime.now().add(const Duration(days: 45)),
      addons: const ['Road Tax', 'PA'],
      premium: 980,
    );
  }

  static Future<List<Claim>> fetchClaims() async {
    await Future.delayed(const Duration(milliseconds: 350));
    return [
      Claim(id: 'CLM-001', policyNo: 'POL123456', status: 'Pending', submittedAt: DateTime.now().subtract(const Duration(days: 2)), photos: const []),
      Claim(id: 'CLM-002', policyNo: 'POL123456', status: 'Approved', submittedAt: DateTime.now().subtract(const Duration(days: 30)), photos: const []),
    ];
  }

  static Future<List<TransactionModel>> fetchTransactions() async {
    await Future.delayed(const Duration(milliseconds: 350));
    return [
      TransactionModel(id: 'TX-001', date: DateTime.now().subtract(const Duration(days: 10)), insurer: 'AXA', amount: 980, status: 'Paid'),
      TransactionModel(id: 'TX-002', date: DateTime.now().subtract(const Duration(days: 370)), insurer: 'Etiqa', amount: 900, status: 'Paid'),
    ];
  }
}


