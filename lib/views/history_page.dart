import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/emi_controller.dart';
import '../data/emi_model.dart';

class HistoryPage extends GetView<EmiController> {
  const HistoryPage({super.key});

  DateTime _nextInstallmentStrictAfterToday({
    required DateTime today,
    required int billingDay, // 1..31
  }) {
    DateTime buildDate(int y, int m) {
      final lastDay = DateTime(y, m + 1, 0).day;
      final day = billingDay <= lastDay ? billingDay : lastDay;
      return DateTime(y, m, day);
    }

    // This month due date
    final thisMonthDue = buildDate(today.year, today.month);

    // Strict: if today is ON or AFTER due date => go next month
    if (!today.isBefore(thisMonthDue)) {
      final ny = (today.month == 12) ? today.year + 1 : today.year;
      final nm = (today.month == 12) ? 1 : today.month + 1;
      return buildDate(ny, nm);
    }

    // Otherwise this month due is next
    return thisMonthDue;
  }

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(
      locale: 'en_BD',
      symbol: '৳ ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Clear all',
            onPressed: () async {
              if (controller.history.isEmpty) return;
              await controller.clearAll();
              Get.snackbar('Cleared', 'History cleared');
            },
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.history.isEmpty) {
          return const Center(
            child: Text('No history yet. Save a calculation.'),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final EmiModel item = controller.history[index];
            final createdDate = DateTime.fromMillisecondsSinceEpoch(item.createdAt);

            // billing day = saved day-of-month
            final billingDay = createdDate.day;

            final nextDate = _nextInstallmentStrictAfterToday(
              today: DateTime.now(),
              billingDay: billingDay,
            );

            return Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                onTap: () => _showDetailsSheet(context, item, money),
                title: Text(item.purpose),

                // Purpose + EMI (bold amount) + Next Installment (bold date)
                subtitle: Text.rich(
                  TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      const TextSpan(text: 'EMI: '),
                      TextSpan(
                        text: money.format(item.emi),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const TextSpan(text: '\n'),
                      const TextSpan(text: 'Next Installment: '),
                      TextSpan(
                        text: DateFormat('dd MMM yyyy').format(nextDate),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (item.id == null) return;
                    await controller.deleteItem(item.id!);
                    Get.snackbar('Deleted', 'Item removed');
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }

  // 🔹 Bottom Sheet Details
  void _showDetailsSheet(BuildContext context, EmiModel item, NumberFormat money) {
    final createdDate = DateTime.fromMillisecondsSinceEpoch(item.createdAt);

    final billingDay = createdDate.day;

    final nextDate = _nextInstallmentStrictAfterToday(
      today: DateTime.now(),
      billingDay: billingDay,
    );

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.purpose,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Saved: ${DateFormat('dd MMM yyyy, hh:mm a').format(createdDate)}',
                ),

                const SizedBox(height: 12),

                _DetailRow(
                  label: 'Next Installment Date',
                  value: DateFormat('dd MMM yyyy').format(nextDate),
                  bold: true,
                ),

                const SizedBox(height: 16),

                _DetailRow(
                  label: 'Loan Amount',
                  value: money.format(item.principal),
                ),
                _DetailRow(
                  label: 'Annual Rate',
                  value: '${item.annualRate.toStringAsFixed(2)} %',
                ),
                _DetailRow(
                  label: 'Tenure',
                  value: '${item.tenureMonths} months',
                ),
                const Divider(height: 24),

                _DetailRow(
                  label: 'Monthly EMI',
                  value: money.format(item.emi),
                  bold: true,
                ),
                _DetailRow(
                  label: 'Total Interest',
                  value: money.format(item.totalInterest),
                ),
                _DetailRow(
                  label: 'Total Payment',
                  value: money.format(item.totalPayment),
                ),

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// 🔹 Detail Row Widget
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _DetailRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : Theme.of(context).textTheme.bodyLarge;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: style),
        ],
      ),
    );
  }
}