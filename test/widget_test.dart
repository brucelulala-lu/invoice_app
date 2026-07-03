import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:invoice_app/app.dart';

void main() {
  testWidgets('app boots to the history tab with an empty state',
      (WidgetTester tester) async {
    await initializeDateFormatting('zh_TW');
    await tester.pumpWidget(
      const ProviderScope(child: InvoiceApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('發票記帳'), findsOneWidget);
    expect(find.text('還沒有掃描任何發票'), findsOneWidget);
  });
}
