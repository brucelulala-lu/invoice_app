import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/expense_category.dart';
import '../../data/models/invoice.dart';
import '../../data/repositories/invoice_repository.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoices = ref.watch(invoiceListProvider);
    final currency = NumberFormat.currency(locale: 'zh_TW', symbol: 'NT\$');

    if (invoices.isEmpty) {
      return const Center(child: Text('還沒有掃描任何發票'));
    }

    final byMonth = <String, List<Invoice>>{};
    for (final invoice in invoices) {
      byMonth.putIfAbsent(invoice.monthKey, () => []).add(invoice);
    }
    final sortedMonths = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      itemCount: sortedMonths.length,
      itemBuilder: (context, index) {
        final month = sortedMonths[index];
        final monthInvoices = byMonth[month]!;
        final subtotal =
            monthInvoices.fold<int>(0, (sum, i) => sum + i.totalAmount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(month,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(currency.format(subtotal),
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            for (final invoice in monthInvoices)
              ListTile(
                leading: Text(
                  _categoryIcon(invoice.categoryId),
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(invoice.sellerName ?? invoice.invoiceNumber),
                subtitle: Text(
                    DateFormat.Md('zh_TW').format(invoice.invoiceDate)),
                trailing: Text(currency.format(invoice.totalAmount)),
              ),
          ],
        );
      },
    );
  }

  String _categoryIcon(String? categoryId) {
    final match = ExpenseCategory.defaults
        .where((c) => c.id == categoryId)
        .toList();
    return match.isEmpty ? '📄' : match.first.icon;
  }
}
