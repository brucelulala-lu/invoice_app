import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/expense_category.dart';
import '../../data/repositories/invoice_repository.dart';

class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key});

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  String? _selectedMonth;

  @override
  Widget build(BuildContext context) {
    final invoices = ref.watch(invoiceListProvider);
    final currency = NumberFormat.currency(locale: 'zh_TW', symbol: 'NT\$');

    if (invoices.isEmpty) {
      return const Center(child: Text('還沒有掃描任何發票'));
    }

    final months = invoices.map((i) => i.monthKey).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    final month = _selectedMonth ?? months.first;
    final monthInvoices = invoices.where((i) => i.monthKey == month).toList();
    final total = monthInvoices.fold<int>(0, (sum, i) => sum + i.totalAmount);

    final byCategory = <String, int>{};
    for (final invoice in monthInvoices) {
      final key = invoice.categoryId ?? 'other';
      byCategory[key] = (byCategory[key] ?? 0) + invoice.totalAmount;
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButton<String>(
            value: month,
            items: [
              for (final m in months)
                DropdownMenuItem(value: m, child: Text(m)),
            ],
            onChanged: (value) => setState(() => _selectedMonth = value),
          ),
          const SizedBox(height: 8),
          Text('本月總額', style: Theme.of(context).textTheme.titleMedium),
          Text(currency.format(total),
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          if (byCategory.isNotEmpty)
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    for (final entry in byCategory.entries)
                      PieChartSectionData(
                        value: entry.value.toDouble(),
                        title: _categoryName(entry.key),
                        radius: 80,
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                for (final entry in byCategory.entries)
                  ListTile(
                    leading: Text(_categoryIcon(entry.key),
                        style: const TextStyle(fontSize: 24)),
                    title: Text(_categoryName(entry.key)),
                    trailing: Text(currency.format(entry.value)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ExpenseCategory? _category(String id) {
    final match =
        ExpenseCategory.defaults.where((c) => c.id == id).toList();
    return match.isEmpty ? null : match.first;
  }

  String _categoryIcon(String id) => _category(id)?.icon ?? '📄';
  String _categoryName(String id) => _category(id)?.name ?? '其他';
}
