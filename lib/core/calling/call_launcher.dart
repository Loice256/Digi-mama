import 'package:flutter/services.dart';

/// How a video call should be placed.
enum VideoCallVia { phone, whatsapp }

/// Result of trying to start a call.
enum CallLaunchResult {
  /// The phone dialer / WhatsApp was opened.
  opened,

  /// No calling app could be opened; the number was copied instead.
  copied,

  /// The number had no usable digits.
  invalid,
}

/// Shared calling bridge used by SOS (voice calls) and Asha (video calls).
///
/// Both go through the same native Android channel. When the channel is not
/// available (web, desktop, tests) or no app can handle the call, the number
/// is copied to the clipboard so the mother can still call by hand.
class CallLauncher {
  const CallLauncher._();

  static const MethodChannel _channel = MethodChannel(
    'org.digimama.digimama_app/emergency_call',
  );

  /// Keeps digits and a single leading "+".
  static String sanitize(String raw) {
    final trimmed = raw.trim();
    final buffer = StringBuffer();
    for (var i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];
      final code = ch.codeUnitAt(0);
      if ((code >= 48 && code <= 57) || (ch == '+' && buffer.isEmpty)) {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  /// International digits for WhatsApp links (no "+"). Local Ugandan numbers
  /// such as 0772 123 456 become 256772123456.
  static String internationalDigits(String raw) {
    var digits = sanitize(raw).replaceAll('+', '');
    if (digits.startsWith('0') && digits.length == 10) {
      digits = '256${digits.substring(1)}';
    }
    return digits;
  }

  /// Opens the phone dialer with [phone] filled in (SOS voice call).
  static Future<CallLaunchResult> dial(String phone) =>
      _launch('dialNumber', phone, {'phone': sanitize(phone)});

  /// Starts a video call to [phone] via the phone dialer (video mode, where
  /// the network supports it) or WhatsApp.
  static Future<CallLaunchResult> videoCall(String phone, VideoCallVia via) =>
      _launch('videoCall', phone, {
        'phone': sanitize(phone),
        'waDigits': internationalDigits(phone),
        'via': via.name,
      });

  static Future<CallLaunchResult> _launch(
    String method,
    String rawPhone,
    Map<String, String> args,
  ) async {
    if (sanitize(rawPhone).replaceAll('+', '').isEmpty) {
      return CallLaunchResult.invalid;
    }
    var opened = false;
    try {
      opened = await _channel.invokeMethod<bool>(method, args) ?? false;
    } catch (_) {
      opened = false;
    }
    if (opened) return CallLaunchResult.opened;
    try {
      await Clipboard.setData(ClipboardData(text: rawPhone));
    } catch (_) {}
    return CallLaunchResult.copied;
  }
}
