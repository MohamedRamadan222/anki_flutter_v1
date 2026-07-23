import 'package:hive/hive.dart';

part 'card_model.g.dart';

@HiveType(typeId: 1)
class CardModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String deckId;

  @HiveField(2)
  late String question;

  @HiveField(3)
  late String answer;

  @HiveField(4)
  int interval = 0;

  @HiveField(5)
  double easeFactor = 2.5;
  @HiveField(6)
  int repetitions = 0;

  @HiveField(7)
  late DateTime dueDate;

  @HiveField(8)
  DateTime? lastReviewed;
}
