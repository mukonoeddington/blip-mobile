import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/repositories/repositories.dart';

enum AuthStatus { unknown, signedOut, signedIn }

const devPhoneNumber = '263773356216';
const devUserId = 'wa_$devPhoneNumber';

class AuthState extends Equatable {
  const AuthState({
    required this.status,
    this.user,
    this.uid,
    this.errorMessage,
  });

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  const AuthState.signedOut([String? errorMessage])
    : this(status: AuthStatus.signedOut, errorMessage: errorMessage);

  AuthState.signedIn(User user)
    : this(status: AuthStatus.signedIn, user: user, uid: user.uid);

  const AuthState.devSignedIn()
    : this(status: AuthStatus.signedIn, uid: devUserId);

  final AuthStatus status;
  final User? user;
  final String? uid;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, uid, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.authRepository, required this.userRepository})
    : super(const AuthState.unknown()) {
    if (kDebugMode) {
      emit(const AuthState.devSignedIn());
    } else {
      _subscription = authRepository.authStateChanges.listen(_onAuthChanged);
    }
  }

  final AuthRepository authRepository;
  final UserRepository userRepository;
  StreamSubscription<User?>? _subscription;

  Future<void> signInWithGoogle() async {
    try {
      await authRepository.signInWithGoogle();
    } on Object catch (error) {
      emit(AuthState.signedOut(error.toString()));
    }
  }

  Future<void> signOut() async {
    if (kDebugMode) {
      emit(const AuthState.devSignedIn());
      return;
    }
    await authRepository.signOut();
  }

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      emit(const AuthState.signedOut());
      return;
    }

    await userRepository.ensureUserDocument(
      user.uid,
      phoneNumber: user.phoneNumber,
    );
    emit(AuthState.signedIn(user));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
