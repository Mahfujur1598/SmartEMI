import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/emi_controller.dart';

class CalculatorPage extends GetView<EmiController> {
  const CalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(
      locale: 'en_BD',
      symbol: '৳ ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart EMI'),
        actions: [
          IconButton(
            tooltip: 'Save to history',
            onPressed: () async {
              await controller.saveCurrentToHistory();
              Get.snackbar('Saved', 'Calculation saved to history');
            },
            icon: const Icon(Icons.bookmark_add_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Purpose (Dropdown)
            Obx(() {
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Loan Purpose',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: controller.selectedPurpose.value,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: controller.purposes
                            .map(
                              (p) => DropdownMenuItem(value: p, child: Text(p)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) controller.selectedPurpose.value = v;
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),

            // Loan Amount (TextField + Slider synced)
            Obx(() {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Loan Amount',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller.principalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixText: '৳ ',
                          border: OutlineInputBorder(),
                          hintText: 'e.g. 500000',
                        ),
                        onChanged: controller.setPrincipalFromText,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        money.format(controller.principal.value),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Slider(
                        min: 10000,
                        max: 10000000,
                        divisions: 999,
                        value: controller.principal.value.clamp(
                          10000,
                          10000000,
                        ),
                        onChanged: controller.setPrincipalFromSlider,
                      ),
                    ],
                  ),
                ),
              );
            }),

            // Rate (TextField + Slider synced)
            Obx(() {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Annual Interest Rate (%)',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller.rateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          suffixText: '%',
                          border: OutlineInputBorder(),
                          hintText: 'e.g. 10.50',
                        ),
                        onChanged: controller.setRateFromText,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${controller.annualRate.value.toStringAsFixed(2)} %',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Slider(
                        min: 0,
                        max: 30,
                        divisions: 300,
                        value: controller.annualRate.value.clamp(0, 30),
                        onChanged: controller.setRateFromSlider,
                      ),
                    ],
                  ),
                ),
              );
            }),

            // Tenure (Slider only)
            Obx(() {
              final months = controller.tenureMonths.value;
              final years = months / 12.0;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tenure',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$months months  •  ${years.toStringAsFixed(1)} years',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Slider(
                        min: 3,
                        max: 360,
                        divisions: 354,
                        value: months.toDouble().clamp(6, 360),
                        onChanged: (v) {
                          controller.tenureMonths.value = v.round();
                          controller.calculate();
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 8),

            // Result
            Obx(() {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _ResultRow(
                        label: 'Monthly EMI',
                        value: money.format(controller.emi.value),
                      ),
                      const Divider(),
                      _ResultRow(
                        label: 'Total Interest',
                        value: money.format(controller.totalInterest.value),
                      ),
                      const Divider(),
                      _ResultRow(
                        label: 'Total Payment',
                        value: money.format(controller.totalPayment.value),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () async {
                          await controller.saveCurrentToHistory();
                          Get.snackbar('Saved', 'Calculation saved to history');
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save'),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;

  const _ResultRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
