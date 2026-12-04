import 'dart:io' show Platform;

import 'package:another_telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/sample_sms.dart';
import 'background.dart';

class RawSms {
  const RawSms({
    required this.sender,
    required this.body,
    required this.receivedAt,
    this.sentAt,
    this.androidId,
  });

  final String sender;
  final String body;
  final DateTime receivedAt;
  final DateTime? sentAt; // service-center time, used for dedupe later
  final int? androidId;
}

/// Where SMS come from. Android reads the real inbox; every other platform
/// (the iOS simulator) gets invented sample messages for the design preview.
abstract class SmsSource {
  factory SmsSource() =>
      Platform.isAndroid ? _AndroidSmsSource() : _SampleSmsSource();

  bool get isReal;
  Future<bool> hasPermission();
  Future<bool> requestPermission();

  /// True after "Don't ask again": only the system settings can grant it now.
  Future<bool> isPermanentlyDenied();
  Future<void> openSettings();
  Future<List<RawSms>> readInbox();

  /// Calls [onMessage] for each SMS that arrives while the app is open. When
  /// it is closed, [backgroundSmsHandler] imports the SMS instead.
  void listen(void Function(RawSms sms) onMessage);
}

class _AndroidSmsSource implements SmsSource {
  final _telephony = Telephony.instance;

  @override
  bool get isReal => true;

  @override
  Future<bool> hasPermission() => Permission.sms.isGranted;

  @override
  Future<bool> requestPermission() async =>
      (await Permission.sms.request()).isGranted;

  @override
  void listen(void Function(RawSms sms) onMessage) {
    _telephony.listenIncomingSms(
      onNewMessage: (m) => onMessage(fromIncoming(m)),
      onBackgroundMessage: backgroundSmsHandler,
    );
  }

  @override
  Future<bool> isPermanentlyDenied() => Permission.sms.isPermanentlyDenied;

  @override
  Future<void> openSettings() => openAppSettings();

  @override
  Future<List<RawSms>> readInbox() async {
    final messages = await _telephony.getInboxSms(
      columns: const [
        SmsColumn.ID,
        SmsColumn.ADDRESS,
        SmsColumn.BODY,
        SmsColumn.DATE,
        SmsColumn.DATE_SENT,
      ],
      sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
    );
    return [
      for (final m in messages)
        RawSms(
          sender: m.address ?? '(unknown)',
          body: m.body ?? '',
          receivedAt: DateTime.fromMillisecondsSinceEpoch(m.date ?? 0),
          sentAt: (m.dateSent == null || m.dateSent == 0)
              ? null
              : DateTime.fromMillisecondsSinceEpoch(m.dateSent!),
          androidId: m.id,
        ),
    ];
  }
}

class _SampleSmsSource implements SmsSource {
  @override
  bool get isReal => false;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  void listen(void Function(RawSms sms) onMessage) {} // no SMS off Android

  @override
  Future<bool> isPermanentlyDenied() async => false;

  @override
  Future<void> openSettings() async {}

  @override
  Future<List<RawSms>> readInbox() async => [
    // Spaced an hour apart, in list order, like a real inbox.
    for (final (i, s) in sampleSms.indexed)
      RawSms(
        sender: s.sender,
        body: s.body,
        receivedAt: DateTime.now().subtract(
          Duration(hours: sampleSms.length - i),
        ),
      ),
  ];
}
