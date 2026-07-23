import 'package:hive/hive.dart';

part 'deck_model.g.dart';

@HiveType(typeId: 0)
class DeckModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  DateTime? createdAt;
}
