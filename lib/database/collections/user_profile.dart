import 'package:isar/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = Isar.autoIncrement;

  late String name;

  String currency = '₹';

  String currencyCode = 'INR';

  String? pin; // Hashed PIN

  bool biometricEnabled = false;

  int lockTimeoutMinutes = 5; // Auto-lock after X minutes

  // Theme: 'dark', 'light', 'system'
  String themeMode = 'dark';

  DateTime createdAt = DateTime.now();
}
