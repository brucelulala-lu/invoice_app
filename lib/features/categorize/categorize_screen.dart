import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/einvoice_qr_parser.dart';
import '../../data/models/expense_category.dart';
import '../../data/models/invoice.dart';
import '../../data/repositories/invoice_repository.dart';

class CategorizeScreen extends ConsumerStatefulWidget {
  final EInvoiceQrData qrData;

  const CategorizeScreen({super.key, required this.qrData});

  @override
  ConsumerState<CategorizeScreen> createState() => _CategorizeScreenState();
}

class _CategorizeScreenState extends ConsumerState<CategorizeScreen> {
  String? _selectedCategoryId;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedCategoryId == null) return;
    final data = widget.qrData;
    final invoice = Invoice(
      id: '${data.invoiceNumber}-${data.randomCode}',
      invoiceNumber: data.invoiceNumber,
      invoiceDate: data.invoiceDate,
      randomCode: data.randomCode,
      salesAmount: data.salesAmount,
      totalAmount: data.totalAmount,
      sellerTaxId: data.sellerTaxId,
      categoryId: _selectedCategoryId,
      rawQrPayload: data.rawPayload,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );
    ref.read(invoiceListProvider.notifier).add(invoice);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'zh_TW', symbol: 'NT\$');
    final dateFormat = DateFormat.yMMMd('zh_TW');

    return Scaffold(
      appBar: AppBar(title: const Text('這筆消費是做什麼用途?')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currency.format(widget.qrData.totalAmount),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(dateFormat.format(widget.qrData.invoiceDate)),
                    Text('發票號碼:${widget.qrData.invoiceNumber}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in ExpenseCategory.defaults)
                  ChoiceChip(
                    label: Text('${category.icon} ${category.name}'),
                    selected: _selectedCategoryId == category.id,
                    onSelected: (_) {
                      setState(() => _selectedCategoryId = category.id);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: '備註(選填)',
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selectedCategoryId == null ? null : _submit,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('儲存'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
