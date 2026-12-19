import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../data/rewards_repository.dart';
import '../../domain/reward.dart';

enum LoadStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = LoadStatus.initial,
    this.rewards = const [],
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final List<Reward> rewards;
  final Failure? failure;
  final DateTime? lastUpdated;

  Reward? get featured => rewards.isEmpty ? null : rewards.first;
  List<Reward> get others =>
      rewards.length <= 1 ? const [] : rewards.sublist(1);
  int get claimedCount => rewards.where((r) => r.isClaimed).length;
  int get availableCount =>
      rewards.where((r) => !r.isClaimed && !r.isExpired).length;

  HomeState copyWith({
    LoadStatus? status,
    List<Reward>? rewards,
    Failure? failure,
    DateTime? lastUpdated,
  }) =>
      HomeState(
        status: status ?? this.status,
        rewards: rewards ?? this.rewards,
        failure: failure,
        lastUpdated: lastUpdated ?? this.lastUpdated,
      );

  @override
  List<Object?> get props => [status, rewards, failure, lastUpdated];
}

/// Today's rewards (`GET /posts/daily`).
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repo) : super(const HomeState()) {
    _sub = _repo.updates.listen(_apply);
  }

  final RewardsRepository _repo;
  late final StreamSubscription<Reward> _sub;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final result = await _repo.daily();
    result.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (list) => emit(state.copyWith(
        status: LoadStatus.success,
        rewards: list,
        lastUpdated: DateTime.now(),
      )),
    );
  }

  void _apply(Reward updated) {
    if (!state.rewards.any((r) => r.id == updated.id)) return;
    emit(state.copyWith(rewards: [
      for (final r in state.rewards)
        r.id == updated.id
            ? updated.copyWith(isClaimed: updated.isClaimed || r.isClaimed)
            : r,
    ]));
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
