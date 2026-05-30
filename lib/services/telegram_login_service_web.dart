import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

class TelegramLoginResult {
  final String telegramUserId;
  final String? username;
  final String? firstName;
  final String? lastName;

  const TelegramLoginResult({
    required this.telegramUserId,
    this.username,
    this.firstName,
    this.lastName,
  });

  String get fullName =>
      [firstName, lastName].where((s) => s != null && s.isNotEmpty).join(' ');
}

class TelegramLoginService {
  // ⚠️ Replace with your Telegram Bot ID
  static const String _botId = 'YOUR_TELEGRAM_BOT_ID';

  static final StreamController<TelegramLoginResult> _controller =
      StreamController<TelegramLoginResult>.broadcast();

  static JSFunction? _messageListener;
  static bool _initialized = false;

  static Stream<TelegramLoginResult> get authResults => _controller.stream;

  static void ensureInit() {
    if (_initialized) return;
    _initialized = true;

    _messageListener = (JSAny? event) {
      try {
        if (event == null || event.isUndefinedOrNull) return;
        final msg = event as web.MessageEvent;

        final origin = msg.origin;
        debugPrint('TelegramLoginService: message from origin=$origin');

        final ownOrigin = web.window.location.origin;
        final isTelegramOrigin = origin == 'https://oauth.telegram.org';
        final isOwnOrigin = origin == ownOrigin;
        if (!isTelegramOrigin && !isOwnOrigin) {
          debugPrint('TelegramLoginService: ignoring message from $origin');
          return;
        }

        final data = msg.data;
        if (data == null || data.isUndefinedOrNull) return;

        final jsonStr = _jsonStringify(data);
        if (jsonStr == null) return;
        debugPrint('TelegramLoginService: raw message = $jsonStr');

        dynamic decoded = jsonDecode(jsonStr);
        if (decoded is String) decoded = jsonDecode(decoded);
        if (decoded is! Map) {
          debugPrint('TelegramLoginService: decoded is not a Map: ${decoded.runtimeType}');
          return;
        }
        final map = Map<String, dynamic>.from(decoded);

        // Format 1: Telegram sends {event:"auth_result", result:{id,...}} from oauth.telegram.org
        if (isTelegramOrigin) {
          final event = map['event'] as String?;
          if (event != 'auth_result') {
            debugPrint('TelegramLoginService: ignoring event=$event');
            return;
          }
          final result = map['result'];
          if (result is! Map) {
            debugPrint('TelegramLoginService: result is not a Map');
            return;
          }
          final userMap = Map<String, dynamic>.from(result);
          final userId = userMap['id']?.toString();
          if (userId == null) return;
          debugPrint('TelegramLoginService: auth success userId=$userId');
          _controller.add(TelegramLoginResult(
            telegramUserId: userId,
            username: userMap['username'] as String?,
            firstName: userMap['first_name'] as String?,
            lastName: userMap['last_name'] as String?,
          ));
          return;
        }

        // Format 2: Our callback page wraps it as { type, tgAuthResult: base64 }
        final type = map['type'] as String?;
        if (type != 'telegram_auth_result') return;

        final tgAuthResult = map['tgAuthResult'] as String?;
        if (tgAuthResult == null || tgAuthResult.isEmpty) return;

        debugPrint('TelegramLoginService: callback tgAuthResult received');
        final userJson = _base64Decode(tgAuthResult);
        debugPrint('TelegramLoginService: decoded user JSON = $userJson');

        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        final userId = userMap['id']?.toString();
        if (userId == null) return;

        debugPrint('TelegramLoginService: callback auth success userId=$userId');
        _controller.add(TelegramLoginResult(
          telegramUserId: userId,
          username: userMap['username'] as String?,
          firstName: userMap['first_name'] as String?,
          lastName: userMap['last_name'] as String?,
        ));
      } catch (e, st) {
        debugPrint('TelegramLoginService: error: $e\n$st');
      }
    }.toJS;

    web.window.addEventListener('message', _messageListener!);
    debugPrint('TelegramLoginService: initialized, listening for postMessages');
  }

  static void openLoginPopup() {
    ensureInit();
    try {
      globalContext.callMethod('openTelegramOAuth'.toJS, _botId.toJS);
      debugPrint('TelegramLoginService: popup opened for botId=$_botId');
    } catch (e) {
      debugPrint('TelegramLoginService: openLoginPopup error: $e');
    }
  }

  static void dispose() {
    if (_messageListener != null) {
      web.window.removeEventListener('message', _messageListener!);
      _messageListener = null;
    }
    _initialized = false;
  }

  static String? _jsonStringify(JSAny value) {
    try {
      final json = globalContext.getProperty('JSON'.toJS) as JSObject;
      final result = json.callMethod('stringify'.toJS, value);
      if (result == null || result.isUndefinedOrNull) return null;
      return (result as JSString).toDart;
    } catch (_) {
      return null;
    }
  }

  static String _base64Decode(String input) {
    String s = input.replaceAll('-', '+').replaceAll('_', '/');
    while (s.length % 4 != 0) {
      s += '=';
    }
    return utf8.decode(base64Decode(s));
  }
}


