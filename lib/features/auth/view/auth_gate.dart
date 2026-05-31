import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../dashboard/view/dashboard_screen.dart';
import '../../spaces/bloc/active_space_cubit.dart';
import '../../spaces/view/onboarding_screen.dart';
import '../bloc/auth_cubit.dart';
import 'sign_in_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _watchedUid;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.uid != current.uid,
      listener: (context, state) {
        _watchActiveSpace(state.uid);
      },
      builder: (context, authState) {
        switch (authState.status) {
          case AuthStatus.unknown:
            return const _LoadingScreen();
          case AuthStatus.signedOut:
            return const SignInScreen();
          case AuthStatus.signedIn:
            _watchActiveSpace(authState.uid);
            return BlocBuilder<ActiveSpaceCubit, ActiveSpaceState>(
              builder: (context, spaceState) {
                if (spaceState.isLoading) return const _LoadingScreen();
                if (spaceState.needsOnboarding) {
                  return OnboardingScreen(uid: authState.uid!);
                }
                if (GoRouterState.of(context).matchedLocation == '/') {
                  return const DashboardScreen();
                }
                return const DashboardScreen();
              },
            );
        }
      },
    );
  }

  void _watchActiveSpace(String? uid) {
    if (uid == null || uid == _watchedUid) return;
    _watchedUid = uid;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ActiveSpaceCubit>().watch(uid);
    });
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
