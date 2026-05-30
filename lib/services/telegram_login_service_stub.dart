// Stub for non-web platforms
class TelegramLoginService {
  static Stream<TelegramLoginResult> get authResults => const Stream.empty();
  static void ensureInit() {}
  static void openLoginPopup() {}
  static void dispose() {}
}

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

