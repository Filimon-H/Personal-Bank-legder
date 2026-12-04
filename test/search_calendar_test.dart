import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/ledger_store.dart';
import 'package:money_tracker/data/search.dart';
import 'package:money_tracker/features/calendar/calendar_screen.dart';
import 'package:money_tracker/features/ledger/ledger_screen.dart';

void main() {
  final store = LedgerStore.sample();
  List<String> find_(TxnQuery q) => [
    for (final t in store.transactions)
      if (q.matches(t, store.accountFor(t))) t.id,
  ];

  test('searches by name, note, account number and amount', () {
    expect(find_(const TxnQuery(text: 'abebe')), ['t1']);
    expect(find_(const TxnQuery(text: 'december rent')), ['t5']);
    expect(find_(const TxnQuery(text: '9012')), containsAll(['t3', 't5']));
    expect(find_(const TxnQuery(text: '1,250')), contains('t1'));
  });

  test('a balance in the SMS does not count as a match', () {
    expect(find_(const TxnQuery(text: '8,430.55')), isEmpty);
  });

  test('filters by amount range and date range, inclusive', () {
    expect(
      find_(const TxnQuery(minCents: 125000, maxCents: 200000)),
      unorderedEquals(['t1', 't6', 't7']),
    );
    final today = DateTime.now();
    expect(
      find_(TxnQuery(from: today, to: today)),
      unorderedEquals(['t1', 't2']),
    );
  });

  Future<void> pumpPhone(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: child));
  }

  testWidgets('typing in the search box narrows the list', (tester) async {
    await pumpPhone(tester, LedgerScreen(store: LedgerStore.sample()));
    await tester.enterText(find.byKey(const ValueKey('search')), 'ride');
    await tester.pump();
    expect(find.text('Ride'), findsOneWidget);
    expect(find.text('Abebe K.'), findsNothing);
  });

  testWidgets('tapping a calendar day shows that day', (tester) async {
    await pumpPhone(tester, CalendarScreen(store: LedgerStore.sample()));
    expect(find.text('Abebe K.'), findsOneWidget); // today is selected

    final now = DateTime.now();
    final other = now.day == 1 ? 2 : 1;
    await tester.tap(find.byKey(ValueKey('day-$other')));
    await tester.pump();
    expect(find.text('Abebe K.'), findsNothing);
  });
}
