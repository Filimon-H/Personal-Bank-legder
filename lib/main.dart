import 'dart:io' show Platform;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';

import 'app/theme.dart';
import 'data/importer.dart';
import 'data/ledger_store.dart';
import 'db/database.dart';
import 'db/open.dart';
import 'features/calendar/calendar_screen.dart';
import 'features/home/home_screen.dart';
import 'features/inbox/inbox_screen.dart';
import 'features/ledger/ledger_screen.dart';
import 'features/reports/reports_screen.dart';
import 'sms/sender_registry.dart';
import 'sms/sms_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await senderRegistry.load();
  final AppDatabase db;
  try {
    // The iOS preview has no real data, so it uses a throwaway database.
    db = Platform.isAndroid
        ? await openEncryptedDatabase()
        : AppDatabase(NativeDatabase.memory());
  } catch (e) {
    runApp(_StartupError(e));
    return;
  }
  final store = LedgerStore(db);
  await store.reload();
  runApp(
    MoneyTrackerApp(store: store, importer: SmsImporter(db, senderRegistry)),
  );
}

class _StartupError extends StatelessWidget {
  const _StartupError(this.error);

  final Object error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            "Couldn't open the ledger database.\n\n$error",
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

class MoneyTrackerApp extends StatelessWidget {
  const MoneyTrackerApp({
    super.key,
    required this.store,
    required this.importer,
  });

  final LedgerStore store;
  final SmsImporter importer;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Money Tracker',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: _Shell(store: store, importer: importer),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({required this.store, required this.importer});

  final LedgerStore store;
  final SmsImporter importer;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  late final _store = widget.store;
  // Debug screenshots only: --dart-define=START_TAB=n opens tab n.
  int _tab = const int.fromEnvironment('START_TAB');

  /// Bumped to make the Bank SMS tab scan again (it then imports).
  final _rescan = ValueNotifier(0);
  late final AppLifecycleListener _lifecycle;
  Future<void> _imports = Future.value();
  final _sms = SmsSource();
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    // The inbox is the source of truth: catch up whenever the app returns.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // Show what the background handler saved while the app was closed.
        _store.reload();
        _rescan.value++;
      },
    );
    widget.importer.reparseUnread().then((n) {
      if (n > 0) _store.reload();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _rescan.dispose();
    _store.dispose();
    super.dispose();
  }

  /// Starts live listening once SMS access is granted (the Bank SMS tab
  /// only reads the inbox after it is).
  void _listen() {
    if (_listening) return;
    _listening = true;
    _sms.listen((sms) {
      // Import the listener's copy now: the inbox may not have it yet.
      // Then rescan, so the Bank SMS tab shows it too.
      _import([sms]).then((_) => _rescan.value++);
    });
  }

  Future<void> _onInboxRead(List<RawSms> messages) {
    _listen();
    return _import(messages);
  }

  /// Imports one at a time, so two scans never write at once.
  Future<void> _import(List<RawSms> messages) {
    return _imports = _imports.then((_) async {
      final result = await widget.importer.importAll(messages);
      if (result.added == 0) return;
      await _store.reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added ${result.added} new '
            'transaction${result.added == 1 ? '' : 's'}',
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(store: _store, onSeeAll: () => setState(() => _tab = 1)),
          LedgerScreen(store: _store),
          CalendarScreen(store: _store),
          ReportsScreen(store: _store),
          InboxScreen(onMessages: _onInboxRead, rescan: _rescan),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.sms_outlined),
            selectedIcon: Icon(Icons.sms),
            label: 'SMS',
          ),
        ],
      ),
    );
  }
}
