import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:todo_app/1_domain/use_cases/load_todo_collections.dart';
import 'package:todo_app/2_application/core/router/router.dart';
import 'package:todo_app/2_application/pages/home/cubit/navigation_todo_cubit.dart';
import 'package:todo_app/2_application/pages/overview/bloc/cubit/todo_overview_cubit.dart';

class BasicApp extends StatelessWidget {
  const BasicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NavigationTodoCubit>(
          create: (context) => NavigationTodoCubit(),
        ),
        // Lives above HomePage so both the sidebar and the overview list
        // share the same cubit (the sidebar can refresh the list).
        BlocProvider<ToDoOverviewCubit>(
          create: (context) => ToDoOverviewCubit(
            loadToDoCollections: LoadToDoCollections(
              toDoRepository: RepositoryProvider.of(context),
            ),
          )..readToDoCollections(),
        ),
      ],
      child: MaterialApp.router(
        title: "ToDo App",
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          GlobalWidgetsLocalizations.delegate,
        ],
        themeMode: ThemeMode.system,
        theme: ThemeData.from(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepOrange,
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData.from(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepOrange,
            brightness: Brightness.dark,
          ),
        ),
        routerConfig: routes,
      ),
    );
  }
}
