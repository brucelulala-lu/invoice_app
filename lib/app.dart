import 'package:flutter/material.dart';

import 'features/history/history_screen.dart';
import 'features/scan/scan_screen.dart';
import 'features/summary/summary_screen.dart';

class InvoiceApp extends StatelessWidget {
  const InvoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '發票記帳',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const _HomeShell(),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _index = 0;

  static const _tabs = [
    HistoryScreen(),
    SummaryScreen(),
  ];

  Future<void> _openScan() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('發票記帳')),
      body: _tabs[_index],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScan,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('掃描發票'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.receipt_long), label: '歷史紀錄'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: '月結算'),
        ],
      ),
    );
  }
}
