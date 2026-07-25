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
      child: MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF5B8A72), // sage green
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF7F7F5),
          // خلفية بيج فاتح جداً بدل الأبيض الصريح
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Color(0xFF2E3D36),
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    );
  }
}
