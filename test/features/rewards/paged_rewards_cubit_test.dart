import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:claim_deck/core/errors/failures.dart';
import 'package:claim_deck/features/rewards/data/rewards_repository.dart';
import 'package:claim_deck/features/rewards/domain/reward.dart';
import 'package:claim_deck/features/rewards/presentation/cubit/home_cubit.dart';
import 'package:claim_deck/features/rewards/presentation/cubit/paged_rewards_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements RewardsRepository {}

Reward reward(int id, {bool claimed = false}) => Reward(
      id: id,
      title: 'Reward $id',
      link: 'https://example.com/$id',
      imageUrl: null,
      rewardType: 'booster',
      amount: 1,
      releasedDate: null,
      expiredDate: null,
      isClaimed: claimed,
      numViews: 0,
      numShares: 0,
    );

void main() {
  late _Repo repo;
  late StreamController<Reward> updates;

  setUp(() {
    repo = _Repo();
    updates = StreamController<Reward>.broadcast();
    when(() => repo.updates).thenAnswer((_) => updates.stream);
  });

  tearDown(() => updates.close());

  PagedRewardsCubit build(PageLoader loader, {bool claimedOnly = false}) =>
      PagedRewardsCubit(
          repository: repo, loader: loader, claimedOnly: claimedOnly);

  blocTest<PagedRewardsCubit, PagedRewardsState>(
    'refresh then loadMore appends the next page without duplicates',
    build: () => build((page) async => Right(page == 1
        ? RewardPage(items: [reward(1), reward(2)], hasMore: true)
        : RewardPage(items: [reward(2), reward(3)], hasMore: false))),
    act: (c) async {
      await c.refresh();
      await c.loadMore();
    },
    verify: (c) {
      expect(c.state.items.map((r) => r.id), [1, 2, 3]);
      expect(c.state.hasMore, isFalse);
      expect(c.state.page, 2);
    },
  );

  blocTest<PagedRewardsCubit, PagedRewardsState>(
    'refresh failure is exposed',
    build: () => build((_) async => const Left(NetworkFailure())),
    act: (c) => c.refresh(),
    verify: (c) {
      expect(c.state.status, LoadStatus.failure);
      expect(c.state.failure, isA<NetworkFailure>());
    },
  );

  blocTest<PagedRewardsCubit, PagedRewardsState>(
    'history inserts a newly claimed reward at the top',
    build: () => build(
      (_) async => Right(RewardPage(
          items: [reward(1, claimed: true)], hasMore: false, total: 1)),
      claimedOnly: true,
    ),
    act: (c) async {
      await c.refresh();
      updates.add(reward(9, claimed: true));
      await Future<void>.delayed(Duration.zero);
    },
    verify: (c) {
      expect(c.state.items.map((r) => r.id), [9, 1]);
      expect(c.state.total, 2);
    },
  );
}
