import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/db_helper.dart';
import '../data/emi_model.dart';

class EmiController extends GetxController {
  //Purpose
  final purposes = <String> [
    'Home Loan',
    'Car Loan',
    'Personal Loan',
    'Education Loan',
    'Business Loan',
    'Other'
  ].obs;
  final selectedPurpose = 'Home Loan'.obs;

  // Inputs
  final principal = 500000.0.obs;
  final annualRate = 10.0.obs;
  final tenureMonths = 240.obs;

  // Outputs
  final emi = 0.0.obs;
  final totalInterest = 0.0.obs;
  final totalPayment = 0.0.obs;

  // UI state
  final currentTab = 0.obs;

  // History
  final history = <EmiModel>[].obs;

  // Text controllers (synced with sliders)
  late final TextEditingController principalCtrl;
  late final TextEditingController rateCtrl;

  @override
  void onInit() {
    super.onInit();

    principalCtrl = TextEditingController(text: principal.value.toStringAsFixed(0));
    rateCtrl = TextEditingController(text: annualRate.value.toStringAsFixed(2));

    calculate();
    loadHistory();
  }

  @override
  void onClose() {
    principalCtrl.dispose();
    rateCtrl.dispose();
    super.onClose();
  }

  void setTab(int index) => currentTab.value = index;

  // --- Sync: Principal ---
  void setPrincipalFromText(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return;

    final v = double.parse(cleaned);
    principal.value = v.clamp(1.0, 10000000.0).toDouble();
    calculate();
  }

  void setPrincipalFromSlider(double v) {
    final clamped = v.clamp(10000.0, 10000000.0).toDouble();
    principal.value = clamped;

    final newText = clamped.toStringAsFixed(0);
    principalCtrl.value = principalCtrl.value.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );

    calculate();
  }



  // --- Sync: Rate ---
  void setRateFromText(String text) {
    final cleaned = text.trim();
    final v = double.tryParse(cleaned);
    if (v == null) return;

    annualRate.value = v.clamp(0.0, 30.0).toDouble();
    calculate();
  }

  void setRateFromSlider(double v) {
    final clamped = v.clamp(0, 30).toDouble();
    annualRate.value = clamped;

    final newText = clamped.toStringAsFixed(2);

    rateCtrl.value = rateCtrl.value.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length)
    );

    calculate();
  }

  // --- Calculation ---
  void calculate() {
    final P = principal.value;
    final n = tenureMonths.value;

    if (n <= 0 || P <= 0) {
      emi.value = 0;
      totalInterest.value = 0;
      totalPayment.value = 0;
      return;
    }

    final r = annualRate.value <= 0 ? 0.0 : (annualRate.value / 12.0 / 100.0);

    double monthlyEmi;
    if (r == 0.0) {
      monthlyEmi = P / n;
    } else {
      final powVal = pow(1 + r, n);
      monthlyEmi = (P * r * powVal) / (powVal - 1);
    }

    final tp = monthlyEmi * n;
    final ti = tp - P;

    emi.value = monthlyEmi;
    totalPayment.value = tp;
    totalInterest.value = ti;
  }

  // --- DB ---
  Future<void> loadHistory() async {
    final items = await DbHelper.instance.getAllHistory();
    history.assignAll(items);
    print("data load======>${items.length}");
  }

  Future<void> saveCurrentToHistory() async {
    final model = EmiModel(
      purpose: selectedPurpose.value,
      principal: principal.value,
      annualRate: annualRate.value,
      tenureMonths: tenureMonths.value,
      emi: emi.value,
      totalInterest: totalInterest.value,
      totalPayment: totalPayment.value,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );


    print("data want to save ${model.principal}");
    await DbHelper.instance.insertHistory(model);
    loadHistory();

  }

  Future<void> deleteItem(int id) async {
    await DbHelper.instance.deleteHistory(id);
    await loadHistory();
  }

  Future<void> clearAll() async {
    await DbHelper.instance.clearHistory();
    await loadHistory();
  }
}