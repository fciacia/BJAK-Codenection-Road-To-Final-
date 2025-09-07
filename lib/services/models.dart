class Insurer {
  final String id;
  final String name;
  final String logoAsset;
  final List<Plan> plans;
  Insurer({required this.id, required this.name, required this.logoAsset, required this.plans});
}

class Plan {
  final String id;
  final String name;
  final String coverageType; // e.g. Comprehensive, Third Party
  final double pricePerYear;
  final List<String> tags;
  Plan({required this.id, required this.name, required this.coverageType, required this.pricePerYear, this.tags = const []});
}

class Quote {
  final String plate;
  final String ic;
  final List<Plan> suggestedPlans;
  Quote({required this.plate, required this.ic, required this.suggestedPlans});
}

class Policy {
  final String policyNo;
  final String insurerName;
  final String plate;
  final String ownerName;
  final DateTime expiryDate;
  final List<String> addons;
  final double premium;
  Policy({required this.policyNo, required this.insurerName, required this.plate, required this.ownerName, required this.expiryDate, required this.addons, required this.premium});
}

class Claim {
  final String id;
  final String policyNo;
  final String status; // Pending, Reviewing, Approved, Rejected
  final DateTime submittedAt;
  final List<String> photos;
  Claim({required this.id, required this.policyNo, required this.status, required this.submittedAt, this.photos = const []});
}

class TransactionModel {
  final String id;
  final DateTime date;
  final String insurer;
  final double amount;
  final String status;
  TransactionModel({required this.id, required this.date, required this.insurer, required this.amount, required this.status});
}


