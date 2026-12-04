# SMS Money Tracker (Flutter): Research and Build Plan

Date: 2026-12-04
Status: Plan, nothing built yet
Scope: Personal use on my own Android phone. Not for Google Play, not for other users.

## 1. The idea in one paragraph

A personal Flutter app that reads the transaction SMS my banks and wallets send me (CBE, Awash, Dashen, telebirr, and others), pulls out the amount, direction (in or out), balance, date and reference, combines all accounts into one ledger, and asks me to add a short description for each transaction ("What was this for?"). The result is a single view of where my money goes across every bank, with no manual typing of amounts.

## 2. Feasibility verdict

| Question | Answer |
|---|---|
| Can Flutter do this? | Yes, on Android. Flutter talks to Android's SMS provider through a plugin. |
| How does it get on my phone? | Installed straight from my computer (`flutter run` or `flutter install` over USB). No app store involved. |
| Does Google Play policy matter? | No. Play's SMS rules only apply to apps published on Play. |
| iPhone? | Out of scope. iOS gives apps no access to SMS. |
| Hardest part | Not the code. It is writing reliable parsers for each bank's SMS wording, and keeping background listening alive if the phone has an aggressive battery saver. |

Because only I use it, a lot of work that a public app needs can be dropped: store review, privacy policy, permission disclosure screens, onboarding guides for other people, translations, and testing on many phone brands.

## 3. How it works (user flow)

1. First launch: grant SMS and notification permission.
2. First scan: read the inbox, keep only messages from my bank senders, parse them, and show "Found 412 transactions across 3 accounts".
3. Live capture: when a new bank SMS arrives, parse it and show a notification:
   "Debit 1,250.00 ETB from CBE ...1234. What was this for?"
4. Describe: tap the notification (or reply inline), type a short note, and pick or confirm a category.
5. Review: a home screen with total in and out this month, balance per account, spend by category, and a list of transactions that still need a description.
6. Fix-ups: edit any transaction, mark one as "transfer between my own accounts" (so it isn't counted twice), or hide noise.

## 4. Android setup for a personal install

- Permissions needed: `READ_SMS` (read the existing inbox), `RECEIVE_SMS` (get new messages as they arrive) and `POST_NOTIFICATIONS` (Android 13+). All are runtime permissions granted once on first launch.
- Install from the computer with `flutter run` or `flutter install` (both use adb). Apps installed this way are usually not blocked by Android's "restricted settings", so the SMS permission can be granted normally.
- If I instead copy the APK to the phone (Telegram, file manager, browser download), Android 13+ blocks the SMS permission for sideloaded apps (Android 15 added SMS to this block). One-time fix: Settings > Apps > [this app] > three-dot menu > "Allow restricted settings", then grant SMS permission again.
- Build a release APK (`flutter build apk --release`) for daily use. A debug build is slower and drains more battery. Keep the signing key safe: updates must be signed with the same key, or the app must be uninstalled first, which deletes its data. Export a CSV before any reinstall.
- Turn off battery optimization for the app once, by hand or through the in-app request (section 10).

## 5. Architecture

```
            Android SMS provider (inbox)            New SMS broadcast
                       |                                   |
             [Inbox scanner]                     [Background SMS listener]
                       \                                   /
                        \                                 /
                         +---> [Sender filter] <---------+
                                     |
                              [Parser engine]
                     (per-bank regex rules, pure Dart)
                                     |
                          parsed? --no--> [Unparsed queue]
                                     |             |  (optional AI fallback,
                                   yes             |   or I fill it by hand)
                                     |             v
                              [Dedupe + store] <---+
                         (encrypted local database)
                                     |
                 +-------------------+--------------------+
                 |                                        |
        [Prompt notification]                    [UI: ledger, totals,
      "What was this for?"                        charts, categories]
```

Key design rule: the SMS inbox is the source of truth. Background listening is only a fast path. Every time the app opens, it re-scans the inbox for anything newer than the last processed message. That way a killed background listener never loses a transaction, it is just picked up later.

### 5.1 Project layout

```
lib/
  main.dart
  app/                    routing, theme, app lock
  core/
    db/                   drift database, tables, DAOs
    security/             encryption key handling, biometric lock
  sms/
    sms_source.dart       inbox read + live listener (wraps the plugin)
    sender_registry.dart  known bank sender IDs
    background.dart       top-level background handler
  parsing/
    models.dart           ParsedTransaction
    parser.dart           Parser interface + registry
    banks/
      cbe_parser.dart
      telebirr_parser.dart
      awash_parser.dart
      ...
    ai_fallback.dart      optional, off by default
  features/
    setup/                permission requests, battery optimization prompt
    ledger/               transaction list, filters, detail and edit
    describe/             "what was this for" sheet
    unparsed/             "Couldn't read these" list (section 9.2)
    insights/             totals, category breakdown, charts
    settings/             banks on or off, export, AI toggle, delete all
test/
  parsing/fixtures/       anonymized real SMS samples per bank
  parsing/*_test.dart
```

## 6. Packages

Check pub.dev for current versions before starting. Versions of these plugins move quickly.

| Need | Package | Notes |
|---|---|---|
| Read inbox, listen for SMS | `another_telephony` | Maintained fork of the abandoned `telephony`. Android-only. Has `getInboxSms` and `listenIncomingSms` with an `onBackgroundMessage` handler. |
| Alternative listener | `easy_sms_receiver` + `flutter_background_service` | Fallback if `another_telephony` gives trouble. |
| Permissions | `permission_handler` | SMS, notifications, and the battery optimization exemption. |
| Local database | `drift` (SQLite) | Typed queries and migrations. The SMS background handler runs in a separate Flutter engine, so drift's in-engine isolate sharing does not cover it. Both sides open their own connection to the same file: enable WAL mode and a `busy_timeout` so concurrent writes don't fail. |
| Encryption at rest | `sqlite3` 3.x with drift (SQLCipher option) | `sqlite3_flutter_libs` and `sqlcipher_flutter_libs` are discontinued; `sqlite3` 3.x replaces both. Set up encryption from the first database version to avoid a migration. Key stored with `flutter_secure_storage` (Android Keystore). The background handler must read the key too. |
| Notifications | `flutter_local_notifications` | Action buttons, plus `onDidReceiveBackgroundNotificationResponse` for taps while the app is closed. Inline text reply on Android needs testing (section 8). |
| Periodic catch-up | `workmanager` | Re-scans the inbox every few hours in case the listener was killed. |
| App lock | `local_auth` | Fingerprint or PIN to open the app. Requires `MainActivity` to extend `FlutterFragmentActivity`. |
| Screen privacy | A few lines of native code in `MainActivity` | Sets `FLAG_SECURE` so balances don't show in the recent-apps switcher. |
| State management | `flutter_riverpod` (or `flutter_bloc`) | Pick one, stay consistent. |
| Charts | `fl_chart` | Monthly bars, category donut. |
| Export | `csv`, `share_plus` | Export the ledger to CSV (also the backup before reinstalls). |
| Optional AI | `http` to an LLM API | Off by default (section 9.2). |

## 7. Data model

```dart
// accounts: one row per bank account or wallet I have
Account {
  id, institution,        // "CBE", "telebirr"
  maskedNumber,           // "1000****1234"
  displayName,            // editable
  currency,               // "ETB"
  lastKnownBalance, lastBalanceAt
}

// raw_sms: every bank SMS seen, parsed or not, for re-parsing later
RawSms {
  id, androidSmsId,       // provider id; null for messages caught by the live
                          // listener until the next inbox scan fills it in
  sender, body,
  sentAt,                 // service-center timestamp (inbox "date_sent",
                          // listener "timestampMillis"), same on both paths
  receivedAt,             // local receive time, may differ between paths
  bodyHash,               // sha256(sender + body + sentAt), used to dedupe
  parseStatus             // parsed | unparsed | ignored | failed
  parserVersion
}

// transactions: the ledger
Transaction {
  id, accountId, rawSmsId,
  direction,              // debit | credit
  amount, currency, fee, vat,   // integers in cents (santim), never double
  balanceAfter,                 // integer cents
  counterparty,           // "Abebe K." / merchant / phone
  reference,              // bank txn ref, used as second dedupe key
  occurredAt,
  categoryId,
  description,            // my answer to "what was this for?"
  isTransferBetweenOwnAccounts,
  needsDescription,       // true until I answer or dismiss
  source                  // regex | ai | manual
}

Category { id, name, icon, isIncome, parentId }

// learned rules: "counterparty X is always Rent"
CategoryRule { id, matchField, matchValue, categoryId, hits }
```

Why `sentAt` and not `receivedAt` in the hash: the same SMS seen by the live listener and later by the inbox scan can carry different receive times. Hashing a timestamp that differs would create duplicate transactions.

Money: store every amount as an integer number of cents (santim). Floating point produces rounding errors in totals and balance checks.

Why keep `RawSms`: when a parser is improved, old unparsed messages can be re-parsed without needing the inbox again.

## 8. The "describe it" prompt

Goal: get a description with as little effort as possible, and never nag.

Flow:

1. A new transaction is saved with `needsDescription = true`.
2. Auto-suggest first: if a `CategoryRule` matches the counterparty, pre-fill the category and description and show a notification that only asks for confirmation ("Rent to Abebe K.? [Yes] [Change]").
3. Otherwise show the notification "Debit 1,250 ETB at XYZ. What was this for?" with actions:
   - Quick category buttons: up to three of my most used categories.
   - "Describe": opens the app straight to a small bottom sheet with a text field and category chips.
   - Inline text reply in the notification (Android "direct reply"). `flutter_local_notifications` supports action inputs, but Android inline reply in background mode is not well documented, so prototype it early. If it is unreliable, keep only the "Describe" deep link.
4. Learn: when I describe a payment to the same counterparty twice with the same category, create a `CategoryRule`.
5. Batch mode: a "To describe (7)" badge on the home screen to clear several at once. Setting: notify each time, daily digest, or never.

## 9. Parsing strategy

### 9.1 Layer 1: per-bank regex parsers (default, offline)

Bank SMS come from fixed templates, so a small set of regexes per bank covers most messages. Every parser implements:

```dart
abstract class BankParser {
  String get institution;                 // "CBE"
  Set<String> get senderIds;              // sender names or short codes as they appear
  int get version;
  ParsedTransaction? tryParse(String body, DateTime receivedAt);
}
```

Example shape only. The wording below is invented to show the technique. Real patterns must come from my real messages (section 9.4).

```dart
// Hypothetical CBE-style debit:
// "Dear Customer, your Account 1****1234 has been debited with ETB 1,250.00
//  on 03/12/2026. Your current balance is ETB 8,430.55. Ref: FT26337ABCD"
final _debit = RegExp(
  r'Account\s+(?<acct>[\d*]+).*?debited with ETB\s*(?<amt>[\d,]+\.\d{2})'
  r'.*?balance is ETB\s*(?<bal>[\d,]+\.\d{2})(?:.*?Ref:?\s*(?<ref>\w+))?',
  caseSensitive: false, dotAll: true,
);
```

Rules for writing parsers:
- Make amount parsing tolerant: commas, "ETB" or "Birr" before or after the number, missing decimals.
- Prefer several narrow patterns (debit, credit, transfer out, transfer in, fee-only, failed) over one large pattern.
- Ignore OTPs, promos and failed transactions explicitly, so they are marked `ignored` and not `unparsed`.
- Some banks send Amharic or mixed-language SMS. Collect samples in both.
- Dates: confirm from samples whether each bank writes dd/mm/yyyy or mm/dd/yyyy, and whether any use the Ethiopian calendar. If the date in the body is missing or ambiguous, use the SMS `sentAt` timestamp. Store all times in UTC and display them in East Africa Time (UTC+3).
- Bump `version` when a parser changes, then re-parse `unparsed` rows on upgrade.

### 9.2 Layer 2: AI fallback (optional, off by default)

Ship v1 without AI. Unparsed messages go to a "Couldn't read these" list where I fill in the amount in two taps, and I use what lands there to write new regex rules.

If the unparsed rate stays high, add an opt-in cloud LLM fallback (for example the Claude API with a strict JSON output schema). Because this is personal use, no backend proxy is needed: I paste my own API key into Settings, where it is stored with `flutter_secure_storage` and never hard-coded in the source. Send only the single SMS body. Remember that this does send that message to an outside service.

Existing projects that confirm this "regex first, AI as fallback" pattern: PennyWise AI (open-source Android, on-device), Gefini (Flutter, Gemini API), LABAM (Flutter, local processing).

### 9.3 Dedupe and transfers

- Primary key: `bodyHash`. Secondary key: `(institution, reference)` when a reference exists. Some banks send the same alert twice.
- Transfers between my own accounts (CBE to telebirr) produce a debit and a matching credit. Detect a pair (same amount, opposite direction, within about 10 minutes, both accounts mine) and suggest marking it as an internal transfer, so it isn't counted as spending. Compare the principal amounts, not debit totals: the sending side's debit often includes a fee and VAT. Count the fee as a real expense.
- Catch-up scans: query the inbox by `sentAt` with a small overlap window (for example the last hour before the newest stored message) instead of trusting `_id` order. The hash dedupe absorbs the overlap.

### 9.4 Collecting real samples (do this first)

1. For each bank or wallet I use, copy 10 to 30 messages covering debit, credit, transfer in and out, ATM, POS, airtime and bill payment, fees, failed transactions and OTPs.
2. Replace account digits and names in the copies kept in the repo, keeping the structure and punctuation exactly. (This matters only if the code ever goes to a public Git host.)
3. Save them as fixtures in `test/parsing/fixtures/<bank>.txt` with the expected parse result next to each.
4. Every parser has a unit test that runs over all fixtures. This is the main quality gate for the whole app.

A small hidden "debug" screen in the app can list unparsed bank SMS so new samples are easy to collect.

## 10. Background behavior on my phone

- `another_telephony` runs a top-level Dart function in a background isolate when an SMS arrives. That function must open its own database connection, parse, save, and show the notification. It cannot use any state from the UI isolate.
- Many phones (Tecno, Infinix, itel, Xiaomi, and to a lesser degree Samsung) aggressively kill background work. Mitigations:
  - Catch-up scan on every app open, plus a `workmanager` periodic job.
  - Turn off battery optimization for the app once (`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`), plus any brand-specific "auto-start" or "app launch" setting on my phone (see dontkillmyapp.com for the exact steps).
  - Never rely on the listener alone for correctness, only for speed.

## 11. Privacy and security

Bank SMS reveal balances, income and spending. Even for personal use, a lost or borrowed phone is the main risk.

- Everything stays on the phone. No backend, no analytics.
- Encrypt the database, with the key in the Android Keystore via `flutter_secure_storage`.
- App lock with fingerprint or PIN, and `FLAG_SECURE` to hide the screen in the recent-apps switcher.
- Read only from allow-listed bank senders. Never read or store personal conversations.
- Settings has "Delete all data" and "Export CSV".
- No legal obligations apply as long as only my own data is processed. If I later give the app to family or friends, Ethiopia's Personal Data Protection Proclamation No. 1321/2024 and Play policy become relevant again and need a fresh look.

## 12. Build phases

### Phase 0: Samples and spike (2 to 3 days)
- Collect sample SMS for each bank I use (section 9.4).
- Flutter project, Android only, `minSdk` 23 or higher.
- Spike: request permission, read the inbox, filter by one sender, print bodies, on my phone.
- Exit check: I can see my real bank SMS in a debug list.

### Phase 1: Parsing engine (3 to 5 days)
- `BankParser` interface, registry and parsers for my banks, with fixture tests.
- Dedupe logic, transfer-pair detection.
- Exit check: over 95% of fixture messages parse correctly, and the test suite is green.

### Phase 2: Storage and ledger UI (4 to 6 days)
- Drift schema with encryption, first-run scan, ledger list, account balances, transaction detail and edit, categories.
- Exit check: a full inbox import shows a correct combined ledger whose balances match the latest SMS for each account.

### Phase 3: Live capture and describe prompt (3 to 5 days)
- Background listener, notification with quick categories and a "Describe" deep link, prototype of inline reply, learned category rules, "To describe" queue, catch-up scan and workmanager job.
- Exit check: on my phone, a new bank SMS produces a notification within seconds, and a killed app still catches up on the next open.

### Phase 4: Insights and polish (2 to 4 days)
- Monthly in and out, category breakdown, per-account trend, search and filters, CSV export, app lock, delete all.
- Exit check: a month of real use without needing to fix data by hand.

### Later, only if wanted
- AI fallback (opt-in) for unparsed messages.
- Budgets and alerts ("you've spent 80% of your food budget").
- Home-screen widget with this month's spend.

Rough total for v1 (phases 0 to 4): about 3 to 4 weeks full-time, longer if built part-time.

## 13. Testing

- Unit: every parser against every fixture, plus amount, date and currency edge cases.
- Golden data: a fixture inbox of about 200 of my messages producing an expected ledger snapshot.
- On my own phone: permission flow, background delivery with the app swiped away, after a reboot, and with battery saver on.
- Privacy check: confirm no network calls happen while the AI toggle is off (airplane mode test).

## 14. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Bank changes SMS wording | Transactions silently missed | `unparsed` queue visible in the UI, versioned parsers, re-parse on update |
| Background listener killed | Late prompts | Inbox is the source of truth, catch-up scan, workmanager |
| Reinstall or lost signing key wipes data | Ledger and descriptions lost | Keep the keystore backed up, export CSV regularly |
| Phone lost or borrowed | Financial data exposed | Encryption, app lock, `FLAG_SECURE` |
| Double counting transfers | Wrong totals | Transfer-pair detection and an "own transfer" flag |
| Amharic or mixed messages | Lower parse rate | Collect Amharic samples early, separate patterns |

## 15. Open questions

1. Which banks and wallets do I use? (For example CBE, telebirr, Awash, Dashen, Abyssinia, M-Pesa.)
2. Which phone (brand, model, Android version)? This decides how much background-killing to fight.
3. Is an opt-in cloud AI fallback acceptable later, or must everything stay on the phone?
4. Notification for every transaction, or a daily "describe these" digest by default?

## 16. Next concrete step

Copy 10 or more sample SMS from each of the first two banks (exact wording). With those, Phase 0 and the first parsers can start right away.

## Sources

- Google, Learn about restricted settings: https://support.google.com/android/answer/12623953
- 9to5Google, Android 15 sideloaded app restrictions (SMS added): https://9to5google.com/2024/09/12/android-15-sideloaded-apps-restrictions/
- Android Authority, Android 15 restricted settings and sideloading: https://androidauthority.com/android-15-restricted-settings-sideloading-3481098
- another_telephony on pub.dev: https://pub.dev/packages/another_telephony
- easy_sms_receiver on pub.dev: https://pub.dev/packages/easy_sms_receiver
- flutter_local_notifications on pub.dev: https://pub.dev/packages/flutter_local_notifications
- flutter_local_notifications issue on Android direct reply: https://www.github.com/MaikuB/flutter_local_notifications/issues/2284
- Don't kill my app (brand-specific battery settings): https://dontkillmyapp.com
- telebirr FAQ (SMS alert for every transaction): https://www.ethiotelecom.et/telebirr/faq/
- CBE mobile banking: https://combanketh.et/en/mobile-banking
- PennyWise AI (open-source on-device SMS expense tracker): https://github.com/sarim2000/pennywiseai-tracker
- PennyWise write-up: https://dev.to/sarim2000/how-i-built-a-privacy-first-expense-tracker-with-100-on-device-ai-1bf
- Gefini (Flutter + Gemini SMS parsing): https://ai.google.dev/competition/projects/gefini
- LABAM (Flutter, local SMS processing): https://sites.google.com/view/labamapp/home

Notes on evidence: no official template for CBE or other Ethiopian bank SMS was found online, so the regex in section 9.1 is illustrative only. Re-check package versions at build time.
