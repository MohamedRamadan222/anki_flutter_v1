import 'package:anki_flutter/cubit/deck/deck_cubit.dart';
import 'package:anki_flutter/repository/flashcard_repository.dart';
import 'package:anki_flutter/ui/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'cubit/card/card_cubit.dart';
import 'data/datasources/local_data_source.dart';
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

  @override
  Widget build(BuildContext context) {
    final localDataSource = LocalDataSource();
    final repository = FlashcardRepository(localDataSource);

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DeckCubit(repository)),
        BlocProvider(create: (_) => CardCubit(repository)),
      ],
      child: MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen()),
    );
  }
}
