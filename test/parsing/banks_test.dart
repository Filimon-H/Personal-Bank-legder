import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/sample_sms.dart';
import 'package:money_tracker/models/models.dart';
import 'package:money_tracker/parsing/banks.dart';
import 'package:money_tracker/parsing/classify.dart';
import 'package:money_tracker/parsing/parser.dart';
import 'package:money_tracker/sms/sender_registry.dart';

void main() {
  test('telebirr transfer', () {
    final p = parseSms('telebirr', sampleSms[0].body)!;
    expect(p.direction, Direction.debit);
    expect(p.amountCents, 2000);
    expect(p.feeCents, 100);
    expect(p.balanceCents, 136605);
    expect(p.counterparty, 'sara tesfaye');
    expect(p.reference, 'AA00000AAA');
    expect(p.occurredAt, DateTime.utc(2026, 12, 4, 12, 20, 16));
  });

  test('CBE debit counts every charge', () {
    final p = parseSms('CBE', sampleSms[1].body)!;
    expect(p.amountCents, 200000);
    expect(p.feeCents, 1200);
    expect(p.balanceCents, 1199137);
    expect(p.account, '0000');
    expect(p.reference, 'v2-AAAAexample');
    expect(p.occurredAt, isNull);
  });

  test('CBE transfer', () {
    final p = parseSms('CBE', sampleSms[2].body)!;
    expect(p.amountCents, 530000);
    expect(p.feeCents, 240);
    expect(p.balanceCents, 1400337);
    expect(p.counterparty, 'Sara Tesfaye Haile');
    expect(p.account, '0000'); // same account as the 1****0000 mask
  });

  test('Dashen credit with a 12-hour time', () {
    final p = parseSms('Dashen', sampleSms[3].body)!;
    expect(p.direction, Direction.credit);
    expect(p.amountCents, 500000);
    expect(p.balanceCents, 6846935);
    expect(p.account, '000');
    expect(p.occurredAt, DateTime.utc(2026, 11, 18, 18, 30, 31));
  });

  test('telebirr package purchase', () {
    final p = parseSms('telebirr', sampleSms[4].body)!;
    expect(p.direction, Direction.debit);
    expect(p.amountCents, 20000);
    expect(p.feeCents, 0);
    expect(p.balanceCents, 185705);
    expect(p.counterparty, 'Internet Weekly Package 4.8 GB');
    expect(p.reference, 'AA00000BBB');
    expect(p.occurredAt, DateTime.utc(2026, 12, 3, 17, 41, 47));
  });

  test('telebirr money received, with a yyyy-MM-dd date', () {
    final p = parseSms('telebirr', sampleSms[5].body)!;
    expect(p.direction, Direction.credit);
    expect(p.amountCents, 200000);
    expect(p.balanceCents, 205705);
    expect(p.counterparty, 'Commercial Bank of Ethiopia');
    expect(p.occurredAt, DateTime.utc(2026, 12, 3, 17, 40, 55));
  });

  test('CBE transfer to a business with dots in its name', () {
    final p = parseSms('CBE', sampleSms[6].body)!;
    expect(p.amountCents, 109800);
    expect(p.feeCents, 120);
    expect(p.balanceCents, 4891875);
    expect(p.counterparty, 'Example Burger Pro. Plc Plaza Bra.');
  });

  test('fee-free messages still parse', () {
    final tb = parseSms(
      'telebirr',
      sampleSms[0].body.replaceFirst(
        RegExp(r'The service fee is .*?ETB 0\.13\. '),
        '',
      ),
    )!;
    expect(tb.amountCents, 2000);
    expect(tb.feeCents, 0);
    expect(tb.balanceCents, 136605);

    final cbe = parseSms(
      'CBE',
      sampleSms[1].body.replaceFirst(
        RegExp(r'Service charge of .*?ETB 2,012\.00\. '),
        '',
      ),
    )!;
    expect(cbe.amountCents, 200000);
    expect(cbe.feeCents, 0);
    expect(cbe.balanceCents, 1199137);
  });

  test('money parsing is strict', () {
    expect(cents('1,366.05'), 136605);
    expect(cents('20'), 2000);
    expect(cents('0.5'), 50);
    for (final bad in ['', '1.005', '-5.00', '1,23.00', '12,34567', '.50']) {
      expect(() => cents(bad), throwsFormatException, reason: bad);
    }
  });

  test('a known format with a malformed amount is not read', () {
    final body = sampleSms[1].body.replaceFirst('2,000.00', '2,000.005');
    expect(parseSms('CBE', body), isNull);
  });

  test('sender names match despite spacing, case and invisible chars', () {
    expect(normalizeSender(' Dashen Bank '), 'dashenbank');
    expect(normalizeSender('DASHEN\u200BBANK'), 'dashenbank');
    expect(normalizeSender('M-PESA'), 'mpesa');
  });

  test('other messages never become transactions', () {
    for (final body in [
      'Your OTP is 123456. Do not share it.',
      'Get a bonus of ETB 50.00 when you pay with telebirr!',
    ]) {
      for (final bank in ['telebirr', 'CBE', 'Dashen']) {
        expect(parseSms(bank, body), isNull);
      }
    }
  });

  test('outcomes say why a message is not a transaction', () {
    expect(classifySms('CBE', sampleSms[1].body), isA<Parsed>());
    expect(
      (classifySms('CBE', 'Your OTP is 123456.') as Ignored).reason,
      IgnoreReason.otp,
    );
    expect(
      (classifySms(
        'telebirr',
        'Your transfer of ETB 500.00 failed due to insufficient balance.',
      ) as Ignored).reason,
      IgnoreReason.failed,
    );
    expect(
      (classifySms(
        'telebirr',
        'Win ETB 1,000 when you pay with telebirr!',
      ) as Ignored).reason,
      IgnoreReason.promotion,
    );
    expect(
      classifySms(
        'CBE',
        'Your account 1****0000 has been credited with ETB 50.00. Your current balance is ETB 60.00.',
      ),
      isA<Unread>(),
    );
  });
}
