import 'package:isar/isar.dart';

part 'category.g.dart';

enum CategoryType {
  income,
  expense,
}

@collection
class Category {
  Id id = Isar.autoIncrement;

  late String name;

  @enumerated
  late CategoryType type;

  late int icon; // Material icon code point

  late int color; // Color value as int

  DateTime createdAt = DateTime.now();

  @override
  String toString() => 'Category(id: $id, name: $name, type: $type)';
}
