import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/invoice.dart';

class InvoiceListNotifier extends Notifier<List<Invoice>> {
  @override
  List<Invoice> build() => [];

  bool exists(String invoiceNumber, String randomCode) {
    return state.any((invoice) =>
        invoice.invoiceNumber == invoiceNumber &&
        invoice.randomCode == randomCode);
  }

  void add(Invoice invoice) {
    state = [invoice, ...state];
  }

  void updateCategory(String invoiceId, String categoryId) {
    state = [
      for (final invoice in state)
        if (invoice.id == invoiceId)
          invoice.copyWith(categoryId: categoryId)
        else
          invoice,
    ];
  }

  void remove(String invoiceId) {
    state = state.where((invoice) => invoice.id != invoiceId).toList();
  }
}

final invoiceListProvider =
    NotifierProvider<InvoiceListNotifier, List<Invoice>>(
  InvoiceListNotifier.new,
);
