import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../parsing/banks.dart';
import '../../parsing/parser.dart';
import '../../sms/sender_registry.dart';
import '../../sms/sms_source.dart';
import '../../util/money.dart';
import '../banks/banks_screen.dart';

/// A bank SMS and what the parser made of it (null: format not known yet).
typedef _BankSms = ({RawSms sms, String bank, ParsedSms? parsed});

/// Phase 0 spike: shows the raw bank SMS straight from the inbox.
/// On iOS it shows invented sample messages instead.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key, this.onMessages, this.rescan});

  /// Receives every scanned message, to import them into the ledger.
  final Future<void> Function(List<RawSms> messages)? onMessages;

  /// Scans again whenever this notifies (for example on app resume).
  final Listenable? rescan;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _source = SmsSource();
  bool _loading = true;
  bool _granted = false;
  bool _blocked = false;
  bool _showAllSenders = false;
  String? _error;

  // Only bank messages are kept. Personal messages are reduced to a count per
  // sender, so their text never stays in memory.
  List<_BankSms> _bank = const [];
  List<MapEntry<String, int>> _senderCounts = const [];
  int _total = 0;

  @override
  void initState() {
    super.initState();
    senderRegistry.addListener(_reload);
    widget.rescan?.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    senderRegistry.removeListener(_reload);
    widget.rescan?.removeListener(_load);
    super.dispose();
  }

  void _reload() {
    if (_granted) _load();
  }

  int _scan = 0;

  Future<void> _load({bool ask = false}) async {
    final scan = ++_scan; // a newer scan makes this one's result stale
    setState(() {
      _loading = true;
      _error = null;
      _failed = false;
    });
    try {
      final granted = ask
          ? await _source.requestPermission()
          : await _source.hasPermission();
      final blocked = !granted && await _source.isPermanentlyDenied();
      final messages = granted ? await _source.readInbox() : null;
      if (scan != _scan) return;
      _granted = granted;
      _blocked = blocked;
      if (messages != null) {
        _process(messages);
        await widget.onMessages?.call(messages);
      }
    } catch (e) {
      if (scan != _scan) return;
      // Error text can quote SMS content, so only show it in debug builds.
      _error = kDebugMode ? '$e' : null;
      _failed = true;
    }
    if (mounted && scan == _scan) setState(() => _loading = false);
  }

  bool _failed = false;

  void _process(List<RawSms> all) {
    final counts = <String, int>{};
    final bank = <_BankSms>[];
    for (final m in all) {
      counts[m.sender] = (counts[m.sender] ?? 0) + 1;
      final name = senderRegistry.bankFor(m.sender);
      if (name != null) {
        bank.add((sms: m, bank: name, parsed: parseSms(name, m.body)));
      }
    }
    _bank = bank;
    _senderCounts = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    _total = all.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bank SMS'),
        actions: [
          IconButton(
            tooltip: 'Banks and senders',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BanksScreen()),
            ),
            icon: const Icon(Icons.account_balance),
          ),
          IconButton(
            tooltip: 'Re-scan inbox',
            onPressed: _granted && !_loading ? () => _load() : null,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (!_granted) return _permissionPrompt(context);
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Couldn't read your messages. Try again.",
                textAlign: TextAlign.center,
              ),
              if (_error != null) Text(_error!, textAlign: TextAlign.center),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }

    final unread = _bank.where((b) => b.parsed == null).length;
    final header = <Widget>[
      if (!_source.isReal)
        const MaterialBanner(
          content: Text(
            'Sample messages. Real SMS reading only works on Android.',
          ),
          leading: Icon(Icons.info_outline),
          actions: [SizedBox.shrink()],
        ),
      SwitchListTile(
        title: const Text('Show all senders'),
        subtitle: Text(
          '${_bank.length} bank SMS out of $_total'
          '${unread > 0 ? ', $unread not read yet' : ''}. Use this to '
          'find the exact sender names your banks use.',
        ),
        value: _showAllSenders,
        onChanged: (v) => setState(() => _showAllSenders = v),
      ),
      const Divider(height: 1),
    ];

    if (_showAllSenders) {
      return ListView.builder(
        itemCount: header.length + _senderCounts.length,
        itemBuilder: (context, i) {
          if (i < header.length) return header[i];
          final e = _senderCounts[i - header.length];
          final bank = senderRegistry.bankFor(e.key);
          return ListTile(
            dense: true,
            leading: Icon(
              bank != null ? Icons.account_balance : Icons.person_outline,
            ),
            title: Text(e.key),
            subtitle: Text(
              bank != null ? 'Matched: $bank' : 'Tap to add as a bank',
            ),
            onTap: () => showAddSenderDialog(context, sender: e.key),
            trailing: Text('${e.value}'),
          );
        },
      );
    }

    if (_bank.isEmpty) {
      return ListView(
        children: [
          ...header,
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No SMS from known bank senders. Turn on "Show all '
              'senders" and tap your bank to add it.',
            ),
          ),
        ],
      );
    }

    final theme = Theme.of(context);
    return ListView.builder(
      itemCount: header.length + _bank.length,
      itemBuilder: (context, i) {
        if (i < header.length) return header[i];
        final b = _bank[i - header.length];
        return ListTile(
          isThreeLine: true,
          title: Text(
            '${b.bank}  ·  ${formatDay(b.sms.receivedAt)} '
            '${formatTime(b.sms.receivedAt)}',
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _summary(b.parsed),
                style: TextStyle(
                  color: b.parsed == null
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(b.sms.body),
            ],
          ),
        );
      },
    );
  }

  Widget _permissionPrompt(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sms_outlined, size: 56),
            const SizedBox(height: 16),
            const Text(
              'This app reads only SMS from your banks and wallets, '
              'and everything stays on this phone.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (_blocked)
              FilledButton(
                onPressed: () async {
                  await _source.openSettings();
                  if (mounted) _load();
                },
                child: const Text('Open settings to allow SMS'),
              )
            else
              FilledButton(
                onPressed: () => _load(ask: true),
                child: const Text('Allow SMS access'),
              ),
            const SizedBox(height: 12),
            Text(
              'Blocked? Settings > Apps > Money Tracker > ⋮ > '
              '"Allow restricted settings", then try again.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

String _summary(ParsedSms? p) {
  if (p == null) return 'Not read yet';
  final kind = p.direction == Direction.debit ? 'Sent' : 'Received';
  final fee = p.feeCents > 0 ? ' · fee ${formatCents(p.feeCents)}' : '';
  return '$kind ${formatCents(p.amountCents)}$fee · '
      'balance ${formatCents(p.balanceCents)}';
}
