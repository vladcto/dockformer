import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/api_client.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/session_storage.dart';
import '../features/auth/presentation/bloc/auth_cubit.dart';
import '../features/documents/data/documents_repository.dart';
import '../features/documents/presentation/bloc/documents_list_cubit.dart';
import '../features/form_fill/data/form_repository.dart';
import '../features/form_fill/presentation/bloc/form_flow_cubit.dart';
import 'di.dart';
import 'root_gate.dart';

class DockformerApp extends StatelessWidget {
  const DockformerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: sl<AuthRepository>()),
        RepositoryProvider<DocumentsRepository>.value(value: sl<DocumentsRepository>()),
        RepositoryProvider<FormRepository>.value(value: sl<FormRepository>()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthCubit(
              repo: sl<AuthRepository>(),
              tokenHolder: sl<AuthTokenHolder>(),
              storage: sl<SessionStorage>(),
            ),
          ),
          BlocProvider(
            create: (_) => DocumentsListCubit(sl<DocumentsRepository>()),
          ),
          BlocProvider(
            create: (_) => FormFlowCubit(sl<FormRepository>()),
          ),
        ],
        child: MaterialApp(
          title: 'Doc2Form',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const RootGate(),
        ),
      ),
    );
  }
}
