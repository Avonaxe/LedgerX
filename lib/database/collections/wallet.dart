import 'package:isar/isar.dart';

part 'wallet.g.dart';

@collection
class Wallet {
  Id id = Isar.autoIncrement;

  late String name;

  double balance = 0.0;

  late int icon; // Material icon code point

  late int color; // Color value as int

  DateTime createdAt = DateTime.now();

  @override
  String toString() => 'Wallet(id: $id, name: $name, balance: $balance)';
}
