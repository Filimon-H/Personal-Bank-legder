import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/sample_sms.dart';
import 'package:money_tracker/features/inbox/inbox_screen.dart';
import 'package:money_tracker/sms/sender_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // Tests run off Android, so the screen uses the sample messages.
  testWidgets('every sample bank SMS is read', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InboxScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('${sampleSms.length} bank SMS'), findsOneWidget);
    expect(find.text('Not read yet'), findsNothing);
    expect(
      find.text('Sent 20.00 · fee 1.00 · balance 1,366.05'),
      findsOneWidget,
    );
  });

  testWidgets('removing a bank sender rescans the inbox', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InboxScreen()));
    await tester.pumpAndSettle();
    final before = sampleSms.length;

    await senderRegistry.remove('DashenBank');
    await tester.pumpAndSettle();
    expect(find.textContaining('${before - 1} bank SMS'), findsOneWidget);
    await senderRegistry.add('DashenBank', 'Dashen');
  });
}
