import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starting list. These are GUESSES: confirm them on the phone from the
/// "Bank SMS" tab and edit them on the Banks screen.
const _defaults = <String, String>{
  'CBE': 'CBE',
  'CBEBirr': 'CBE',
  'telebirr': 'telebirr',
  '127': 'telebirr',
  'Awash': 'Awash',
  'AwashBank': 'Awash',
  'Dashen': 'Dashen',
  'DashenBank': 'Dashen',
};

const _prefsKey = 'bank_senders';

/// Banks that have a parser. A sender must map to one of these for its
/// messages to be read; "Other" senders are only listed.
const supportedBanks = ['CBE', 'telebirr', 'Dashen', 'Awash'];

/// Which SMS senders (names or short numbers) belong to which bank.
class SenderRegistry extends ChangeNotifier {
  Map<String, String> _senders = Map.of(_defaults); // sender -> bank

  Map<String, String> get senders => Map.unmodifiable(_senders);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    // The background SMS handler is a separate copy of the app: re-read so
    // senders edited on screen since it started are seen.
    await prefs.reload();
    final saved = prefs.getString(_prefsKey);
    if (saved == null) return;
    try {
      _senders = Map<String, String>.from(jsonDecode(saved) as Map);
    } on Object {
      return; // unreadable: keep the defaults rather than crash at startup
    }
    notifyListeners();
  }

  /// Returns the bank for a sender address, or null if it isn't listed.
  /// Matches the whole sender, ignoring capitals and surrounding spaces.
  String? bankFor(String? address) {
    if (address == null) return null;
    final a = normalizeSender(address);
    for (final e in _senders.entries) {
      if (normalizeSender(e.key) == a) return e.value;
    }
    return null;
  }

  Future<void> add(String sender, String bank) async {
    final s = sender.trim();
    final b = bank.trim();
    if (s.isEmpty || b.isEmpty) return;
    _senders.removeWhere((k, _) => normalizeSender(k) == normalizeSender(s));
    _senders[s] = b;
    await _save();
  }

  Future<void> remove(String sender) async {
    _senders.remove(sender);
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_senders));
  }
}

final senderRegistry = SenderRegistry();

/// "Dashen Bank", "DASHENBANK" and "Dashen\u200BBank" all become
/// "dashenbank". Removes spaces, dashes, dots and zero-width characters.
String normalizeSender(String sender) =>
    sender.toLowerCase().replaceAll(RegExp(r'[\s\-_.\u200B-\u200D\uFEFF]'), '');
