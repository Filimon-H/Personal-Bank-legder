import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/sms/sender_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('an added sender is matched and survives a restart', () async {
    final registry = SenderRegistry();
    expect(registry.bankFor('8397'), isNull);
    await registry.add(' 8397 ', 'Abyssinia');
    expect(registry.bankFor('8397'), 'Abyssinia');

    final restarted = SenderRegistry();
    await restarted.load();
    expect(restarted.bankFor('8397'), 'Abyssinia');
  });

  test('matching ignores capitals and removal sticks', () async {
    final registry = SenderRegistry();
    expect(registry.bankFor('TELEBIRR'), 'telebirr');
    await registry.remove('telebirr');
    final restarted = SenderRegistry();
    await restarted.load();
    expect(restarted.bankFor('telebirr'), isNull);
  });
}
