import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/ledger_store.dart';
import 'package:money_tracker/data/reports.dart';
import 'package:money_tracker/features/common/masked_amount.dart';
import 'package:money_tracker/features/ledger/ledger_screen.dart';
import 'package:money_tracker/features/reports/reports_screen.dart';
import 'package:money_tracker/models/models.dart';

LedgerTxn t(
  String id,
  Direction d,
  int cents,
  DateTime at, {
  int fee = 0,
  String? category,
  bool own = false,
}) => LedgerTxn(
  id: id,
  accountId: 'cbe',
  direction: d,
  amountCents: cents,
  feeCents: fee,
  occurredAt: at,
  counterparty: id,
  rawSms: '',
  category: category,
  isOwnTransfer: own,
);

Future<void> pumpPhone(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: child));
}

void main() {
  group('report maths', () {
    final txns = [
      t('salary', Direction.credit, 3500000, DateTime(2026, 12, 1, 9)),
      t(
        'lunch',
        Direction.debit,
        45000,
        DateTime(2026, 12, 2, 13),
        fee: 100,
        category: 'Food',
      ),
      t('taxi', Direction.debit, 18000, DateTime(2026, 12, 7, 23, 59)),
      t('topup', Direction.debit, 200000, DateTime(2026, 12, 2), own: true),
      t('november', Direction.debit, 99900, DateTime(2026, 11, 30, 23, 59)),
    ];

    test('month totals, fees and per-day spending', () {
      final r = buildReport(
        ReportPeriod.month,
        DateTime(2026, 12),
        txns,
        (_) => 'CBE',
      );
      expect(r.inCents, 3500000);
      expect(r.outCents, 45100 + 18000); // fee counted, own transfer not
      expect(r.feeCents, 100);
      expect(r.count, 3);
      expect(r.days, 31);
      expect(r.dailyOut[1], 45100); // 2 December
      expect(r.dailyOut[6], 18000); // 7 December, one minute to midnight
      expect(r.byCategory.first, isA<MapEntry<String, int>>());
      expect(
        {for (final e in r.byCategory) e.key: e.value},
        {'Food': 45100, 'Not described': 18000},
      );
    });

    test('weeks run Monday to Sunday', () {
      final start = periodStart(ReportPeriod.week, DateTime(2026, 12, 4));
      expect(start, DateTime(2026, 11, 30)); // a Monday
      final r = buildReport(ReportPeriod.week, start, txns, (_) => 'CBE');
      expect(r.days, 7);
      // 30 Nov to 6 Dec: november and lunch, not the 7 Dec taxi.
      expect(r.outCents, 99900 + 45100);
      expect(shiftPeriod(ReportPeriod.week, start, 1), DateTime(2026, 12, 7));
    });

    test('months step across years', () {
      expect(
        shiftPeriod(ReportPeriod.month, DateTime(2026, 12), 1),
        DateTime(2027, 1),
      );
      expect(
        shiftPeriod(ReportPeriod.month, DateTime(2026, 1), -1),
        DateTime(2025, 12),
      );
    });
  });

  testWidgets('balances are hidden until tapped', (tester) async {
    await pumpPhone(tester, const Scaffold(body: MaskedAmount('8,430.55 ETB')));
    expect(find.text('***** ETB'), findsOneWidget);
    expect(find.text('8,430.55 ETB'), findsNothing);
    await tester.tap(find.byType(MaskedAmount));
    await tester.pump();
    expect(find.text('8,430.55 ETB'), findsOneWidget);
    await tester.tap(find.byType(MaskedAmount));
    await tester.pump();
    expect(find.text('***** ETB'), findsOneWidget);
  });

  testWidgets('bank chips show one bank only', (tester) async {
    await pumpPhone(tester, LedgerScreen(store: LedgerStore.sample()));
    expect(find.text('Abebe K.'), findsOneWidget); // a CBE transaction
    final chip = find.byKey(const ValueKey('bank-telebirr'));
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pump();
    expect(find.text('Abebe K.'), findsNothing);
    expect(find.text('Shoa Supermarket'), findsOneWidget); // telebirr
  });

  testWidgets('reports screen draws the charts', (tester) async {
    await pumpPhone(tester, ReportsScreen(store: LedgerStore.sample()));
    await tester.pumpAndSettle();
    expect(find.text('Spending by category'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(find.text('Money out'), findsOneWidget);
  });
}
