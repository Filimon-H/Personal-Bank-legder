import 'package:flutter/material.dart';

import '../../sms/sender_registry.dart';

/// Add or remove the SMS senders the app treats as banks.
class BanksScreen extends StatelessWidget {
  const BanksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Banks and senders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddSenderDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add sender'),
      ),
      body: ListenableBuilder(
        listenable: senderRegistry,
        builder: (context, _) {
          final entries = senderRegistry.senders.entries.toList()
            ..sort(
              (a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()),
            );
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Only SMS from these senders are read as bank '
                  'messages. Type each one exactly as your Messages app '
                  'shows it.',
                ),
              ),
              for (final e in entries)
                ListTile(
                  leading: const Icon(Icons.account_balance),
                  title: Text(e.value),
                  subtitle: Text('Sender: ${e.key}'),
                  trailing: IconButton(
                    tooltip: 'Remove ${e.key}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => senderRegistry.remove(e.key),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> showAddSenderDialog(BuildContext context, {String? sender}) {
  return showDialog(
    context: context,
    builder: (_) => _AddSenderDialog(sender: sender),
  );
}

class _AddSenderDialog extends StatefulWidget {
  const _AddSenderDialog({this.sender});

  final String? sender;

  @override
  State<_AddSenderDialog> createState() => _AddSenderDialogState();
}

class _AddSenderDialogState extends State<_AddSenderDialog> {
  late final _sender = TextEditingController(text: widget.sender);
  late String? _bank = senderRegistry.bankFor(widget.sender);

  @override
  void dispose() {
    _sender.dispose();
    super.dispose();
  }

  void _save() {
    final bank = _bank;
    if (_sender.text.trim().isEmpty || bank == null) return;
    senderRegistry.add(_sender.text, bank);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Bank sender'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _sender,
            decoration: const InputDecoration(
              labelText: 'Sender name or number',
              hintText: 'e.g. 127',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _bank,
            decoration: const InputDecoration(labelText: 'Bank or wallet'),
            items: [
              for (final b in {...supportedBanks, ?_bank})
                DropdownMenuItem(value: b, child: Text(b)),
            ],
            onChanged: (v) => setState(() => _bank = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
