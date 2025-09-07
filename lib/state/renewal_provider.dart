import 'package:flutter_riverpod/flutter_riverpod.dart';

class RenewalState {
  final int step; // 1..4
  final String plate;
  final String ownerName;
  final String selectedPlanId;
  final bool addonRoadTax;
  final bool addonPA;
  final String paymentMethod; // card,e-wallet,fpx
  final bool paid;

  const RenewalState({
    this.step = 1,
    this.plate = '',
    this.ownerName = '',
    this.selectedPlanId = '',
    this.addonRoadTax = false,
    this.addonPA = false,
    this.paymentMethod = 'card',
    this.paid = false,
  });

  RenewalState copyWith({
    int? step,
    String? plate,
    String? ownerName,
    String? selectedPlanId,
    bool? addonRoadTax,
    bool? addonPA,
    String? paymentMethod,
    bool? paid,
  }) => RenewalState(
    step: step ?? this.step,
    plate: plate ?? this.plate,
    ownerName: ownerName ?? this.ownerName,
    selectedPlanId: selectedPlanId ?? this.selectedPlanId,
    addonRoadTax: addonRoadTax ?? this.addonRoadTax,
    addonPA: addonPA ?? this.addonPA,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    paid: paid ?? this.paid,
  );
}

class RenewalNotifier extends StateNotifier<RenewalState> {
  RenewalNotifier(): super(const RenewalState());

  void next() => state = state.copyWith(step: (state.step < 4) ? state.step + 1 : 4);
  void previous() => state = state.copyWith(step: (state.step > 1) ? state.step - 1 : 1);
  void updateDetails({String? plate, String? ownerName}) => state = state.copyWith(plate: plate, ownerName: ownerName);
  void selectPlan(String planId) => state = state.copyWith(selectedPlanId: planId);
  void toggleRoadTax(bool v) => state = state.copyWith(addonRoadTax: v);
  void togglePA(bool v) => state = state.copyWith(addonPA: v);
  void setPayment(String method) => state = state.copyWith(paymentMethod: method);
  Future<void> pay() async { await Future.delayed(const Duration(milliseconds: 500)); state = state.copyWith(paid: true); }
}

final renewalProvider = StateNotifierProvider<RenewalNotifier, RenewalState>((ref) => RenewalNotifier());


