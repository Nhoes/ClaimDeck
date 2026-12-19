import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../data/rewards_repository.dart';
import '../../domain/reward.dart';
import 'home_cubit.dart';

typedef PageLoader = Future<Either<Failure, RewardPage>> Function(int page);

class PagedRewardsState extends Equatable {
  const PagedRewardsState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.page = 0,
    this.hasMore = true,
    this.loadingMore = false,
    this.total,
    this.failure,
  });

  final LoadStatus status;
  final List<Reward> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final int? total;
  final Failure? failure;

  PagedRewardsState copyWith({
    LoadStatus? status,
    List<Reward>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    int? total,
    Failure? failure,
  }) =>
      PagedRewardsState(
        status: status ?? this.status,
        items: items ?? this.items,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        total: total ?? this.total,
        failure: failure,
      );

  @override
  List<Object?> get props =>
      [status, items, page, hasMore, loadingMore, total, failure];
}

/// Infinite-scroll list used by "More rewards" and "History".
class PagedRewardsCubit extends Cubit<PagedRewardsState> {
  PagedRewardsCubit({
    required RewardsRepository repository,
    required PageLoader loader,
    this.claimedOnly = false,
  })  : _loader = loader,
        super(const PagedRewardsState()) {
    _sub = repository.updates.listen(_apply);
  }

  final PageLoader _loader;

  /// History: a freshly claimed reward is inserted at the top.
  final bool claimedOnly;
  late final StreamSubscription<Reward> _sub;

  Future<void> refresh() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final result = await _loader(1);
    result.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (p) => emit(PagedRewardsState(
        status: LoadStatus.success,
        items: p.items,
        page: 1,
        hasMore: p.hasMore,
        total: p.total,
      )),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.loadingMore ||
        state.status != LoadStatus.success) {
      return;
    }
    emit(state.copyWith(loadingMore: true));
    final next = state.page + 1;
    final result = await _loader(next);
    result.fold(
      (f) => emit(state.copyWith(loadingMore: false, failure: f)),
      (p) {
        final seen = state.items.map((r) => r.id).toSet();
        emit(state.copyWith(
          loadingMore: false,
          items: [
            ...state.items,
            ...p.items.where((r) => !seen.contains(r.id))
          ],
          page: next,
          hasMore: p.hasMore,
          total: p.total,
        ));
      },
    );
  }

  void _apply(Reward updated) {
    final exists = state.items.any((r) => r.id == updated.id);
    if (exists) {
      emit(state.copyWith(items: [
        for (final r in state.items)
          r.id == updated.id
              ? updated.copyWith(isClaimed: updated.isClaimed || r.isClaimed)
              : r,
      ]));
    } else if (claimedOnly &&
        updated.isClaimed &&
        state.status == LoadStatus.success) {
      emit(state.copyWith(
        items: [updated, ...state.items],
        total: state.total == null ? null : state.total! + 1,
      ));
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
