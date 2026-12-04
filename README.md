# Money Tracker

A personal Android app that reads bank and wallet SMS (CBE, telebirr, Dashen,
Awash), turns them into one ledger, and asks what each payment was for.
Everything stays on the phone. See `PLAN copy.md` for the full plan.

## Run it

| Where | Command | What you get |
|---|---|---|
| Android phone (USB debugging on) | `flutter run` | Reads your real SMS inbox |
| iPhone simulator | `flutter run -d iPhone` | Design preview with sample data (iOS can't read SMS) |
| Tests | `flutter test` | Parsers, search, calendar, screens |

Installing with `flutter run` avoids Android's "restricted settings" block. If
you copy the APK to the phone instead, allow it under Settings > Apps > Money
Tracker > ⋮ > "Allow restricted settings".

## Adding a bank

1. On the **Bank SMS** tab, turn on **Show all senders** and tap the bank's
   sender to add it. Saved senders are in `lib/sms/sender_registry.dart`
   (defaults) and on the phone.
2. Messages that say **Not read yet** need a parser in
   `lib/parsing/banks.dart`. Add an anonymized example to
   `lib/data/sample_sms.dart` and a test in `test/parsing/banks_test.dart`.

## Status

Built:
- SMS reading and an editable bank sender list
- Parsers for 7 message formats (CBE, telebirr, Dashen)
- Import into an encrypted on-phone database, on every app open and return.
  Duplicates are skipped; OTPs, failed and promotional messages are ignored.
  Unknown formats are kept and parsed again after parser updates.
- Ledger, search, calendar and "what was this for?" notes, saved across
  restarts
- Delete all data (Home > ⋮)

Not built yet: live SMS listener, daily digest, own-transfer matching, app
lock, CSV export, Awash parser (needs sample messages).

## Build notes

- `android/build.gradle.kts` overrides the Kotlin target of
  `another_telephony` 0.4.1, which otherwise fails to build.
- `permission_handler` is pinned to 12.x: 13.x needs Android API 37.
- App data is excluded from Google backups and phone-to-phone transfer.
- The database is encrypted with SQLite3MultipleCiphers (`hooks:` in
  `pubspec.yaml`). Its random key is kept in the Android Keystore, so
  uninstalling the app makes the data unrecoverable.
- After changing `lib/db/database.dart`, run
  `dart run build_runner build`.
- Release builds are still signed with the debug key. Create a real key
  before daily use, and back it up: losing it means reinstalling and losing
  your data.
