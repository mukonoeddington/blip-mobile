import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/auth/bloc/auth_cubit.dart';
import '../features/spaces/bloc/active_space_cubit.dart';
import '../shared/repositories/repositories.dart';
import '../shared/services/functions_service.dart';
import '../shared/theme/blip_theme.dart';
import 'router.dart';

class BlipApp extends StatelessWidget {
  const BlipApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepository(firebaseAuth: FirebaseAuth.instance);
    final userRepository = UserRepository(
      firestore: FirebaseFirestore.instance,
    );
    final spaceRepository = SpaceRepository(
      firestore: FirebaseFirestore.instance,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: userRepository),
        RepositoryProvider.value(value: spaceRepository),
        RepositoryProvider(
          create: (_) =>
              TransactionRepository(firestore: FirebaseFirestore.instance),
        ),
        RepositoryProvider(
          create: (_) => DebtRepository(firestore: FirebaseFirestore.instance),
        ),
        RepositoryProvider(
          create: (_) =>
              CategoryRepository(firestore: FirebaseFirestore.instance),
        ),
        RepositoryProvider(
          create: (_) =>
              PaymentMethodRepository(firestore: FirebaseFirestore.instance),
        ),
        RepositoryProvider(create: (_) => FunctionsService()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthCubit(
              authRepository: authRepository,
              userRepository: userRepository,
            ),
          ),
          BlocProvider(
            create: (_) => ActiveSpaceCubit(
              userRepository: userRepository,
              spaceRepository: spaceRepository,
            ),
          ),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Blip',
          theme: BlipTheme.dark(),
          routerConfig: createRouter(),
        ),
      ),
    );
  }
}
