import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/ledger_store.dart';
import 'package:money_tracker/features/home/home_screen.dart';
import 'package:money_tracker/features/ledger/ledger_screen.dart';

void main() {
  Future<void> pumpPhone(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: child));
  }

  testWidgets('home screen lays out on a phone-sized screen', (tester) async {
    final store = LedgerStore.sample();
    await pumpPhone(
      tester,
      Scaffold(
        body: HomeScreen(store: store, onSeeAll: () {}),
      ),
    );
    expect(find.text('Total balance'), findsOneWidget);
    expect(find.text('${store.toDescribe.length} to describe'), findsOneWidget);
  });

  testWidgets('describing a transaction removes it from the queue', (
    tester,
  ) async {
    final store = LedgerStore.sample();
    final before = store.toDescribe.length;
    final first = store.toDescribe.first;
    await pumpPhone(tester, LedgerScreen(store: store));

    await tester.tap(find.text(first.counterparty).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'What was this for?'),
      'Loan to a friend',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(store.toDescribe.length, before - 1);
    expect(first.description, 'Loan to a friend');
  });

  test('own transfers are left out of monthly totals', () {
    final store = LedgerStore.sample();
    final before = store.monthOutCents;
    final spend = store.transactions.firstWhere(
      (t) => t.id == 't1',
    ); // dated today, so in this month
    store.describe(spend, isOwnTransfer: true);
    expect(store.monthOutCents, before - spend.amountCents - spend.feeCents);
  });
}
