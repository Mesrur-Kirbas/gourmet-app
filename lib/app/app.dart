import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/collections/cubit/collection_cubit.dart';
import 'package:flutter_gourmet_app/features/collections/repositories/collection_repository.dart';
import 'package:flutter_gourmet_app/app/app_shell.dart';
import 'package:flutter_gourmet_app/features/users/repositories/user_repository.dart';
import 'package:material_ui/material_ui.dart';

class GourmetApp extends StatelessWidget {
  const GourmetApp({super.key});

  @override
  Widget build(BuildContext context) {
    final database = GourmetDatabase.instance;
    return BlocProvider(
      create: (_) => CollectionCubit(
        UserRepository(database),
        CollectionRepository(database),
      )..load(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Gourmet',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC81D3C)),
          scaffoldBackgroundColor: const Color(0xFFFFF9F8),
          useMaterial3: true,
        ),
        home: const AppShell(),
      ),
    );
  }
}
