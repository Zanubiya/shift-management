

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shift_management_project/shift/data/domain/repositories/shift_repositorys.dart';
import 'package:shift_management_project/shift/data/repositories/shift_repo_impls.dart';
import 'package:shift_management_project/shift/presentation/bloc/shift_form/shift_forms_bloc.dart';
import 'package:shift_management_project/shift/presentation/bloc/shift_list/shift_lists_bloc.dart';
import 'package:shift_management_project/shift/presentation/bloc/shift_list/shift_lists_event.dart';
import 'package:shift_management_project/shift/presentation/screen/shift_lists_screen.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ShiftManagementApp());
}

class ShiftManagementApp extends StatelessWidget {
  const ShiftManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ShiftRepository>(
      create: (_) => ShiftRepositoryImpl(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ShiftListBloc>(
            create: (context) => ShiftListBloc(
              repository: context.read<ShiftRepository>(),
            )..add(const LoadShifts()),
          ),
          BlocProvider<ShiftFormBloc>(
            create: (context) => ShiftFormBloc(
              repository: context.read<ShiftRepository>(),
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Shift Management',
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blue,
          ),
          home: const ShiftListScreen(),
        ),
      ),
    );
  }
}