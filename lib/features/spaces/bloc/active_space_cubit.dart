import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';

class ActiveSpaceState extends Equatable {
  const ActiveSpaceState({
    required this.isLoading,
    this.user,
    this.activeSpace,
    this.errorMessage,
  });

  const ActiveSpaceState.loading() : this(isLoading: true);

  final bool isLoading;
  final AppUser? user;
  final Space? activeSpace;
  final String? errorMessage;

  bool get needsOnboarding => !isLoading && (user?.onboarded != true);
  String? get activeSpaceId => user?.activeSpaceId;

  ActiveSpaceState copyWith({
    bool? isLoading,
    AppUser? user,
    Space? activeSpace,
    String? errorMessage,
  }) {
    return ActiveSpaceState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      activeSpace: activeSpace ?? this.activeSpace,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, user, activeSpace, errorMessage];
}

class ActiveSpaceCubit extends Cubit<ActiveSpaceState> {
  ActiveSpaceCubit({
    required this.userRepository,
    required this.spaceRepository,
  }) : super(const ActiveSpaceState.loading());

  final UserRepository userRepository;
  final SpaceRepository spaceRepository;
  StreamSubscription<AppUser?>? _userSubscription;
  StreamSubscription<Space?>? _spaceSubscription;

  void watch(String uid) {
    emit(const ActiveSpaceState.loading());
    _userSubscription?.cancel();
    _spaceSubscription?.cancel();
    _userSubscription = userRepository
        .watchUser(uid)
        .listen(
          (user) {
            emit(state.copyWith(isLoading: false, user: user));
            final activeSpaceId = user?.activeSpaceId;
            if (activeSpaceId == null || activeSpaceId.isEmpty) return;
            _watchSpace(uid, activeSpaceId);
          },
          onError: (Object error) {
            emit(
              ActiveSpaceState(
                isLoading: false,
                errorMessage: error.toString(),
              ),
            );
          },
        );
  }

  Future<void> createFirstSpace(String uid, String name) {
    return spaceRepository.createFirstSpace(uid, name: name);
  }

  void _watchSpace(String uid, String spaceId) {
    _spaceSubscription?.cancel();
    _spaceSubscription = spaceRepository
        .watchSpace(uid, spaceId)
        .listen(
          (space) => emit(state.copyWith(activeSpace: space)),
          onError: (Object error) =>
              emit(state.copyWith(errorMessage: error.toString())),
        );
  }

  @override
  Future<void> close() async {
    await _userSubscription?.cancel();
    await _spaceSubscription?.cancel();
    return super.close();
  }
}
