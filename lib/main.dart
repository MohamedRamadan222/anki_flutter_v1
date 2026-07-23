import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/models/card_model.dart';
import 'data/models/deck_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(DeckModelAdapter());
  Hive.registerAdapter(CardModelAdapter());
  await Hive.openBox<DeckModel>('decksBox');
  await Hive.openBox<CardModel>('cardsBox');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Scaffold());
  }
}
