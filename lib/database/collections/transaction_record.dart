import 'package:isar/isar.dart';

part 'transaction_record.g.dart';

enum TransactionType {
  income,
  expense,
}

enum RecurrenceType {
  none,
  daily,
  weekly,
  monthly,
}

@collection
class TransactionRecord {
  Id id = Isar.autoIncrement;

  late double amount;

  @enumerated
  late TransactionType type;

  late int categoryId;

  late int walletId;

  @Index()
  late DateTime date;

  String? note;

  bool isRecurring = false;

  @enumerated
  RecurrenceType recurrenceType = RecurrenceType.none;

  // Link to recurring parent transaction ID (if auto-generated)
  int? recurringParentId;

  DateTime createdAt = DateTime.now();

  @override
  String toString() =>
      'TransactionRecord(id: $id, amount: $amount, type: $type, date: $date)';
}
