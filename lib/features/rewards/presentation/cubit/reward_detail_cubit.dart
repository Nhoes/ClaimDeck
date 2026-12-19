import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/rewards_repository.dart';
import '../../domain/reward.dart';

enum ClaimOutcome { none, claimed }

class RewardDetailState extends Equatable {
  const RewardDetailState({
    required this.reward,
    this.claiming = false,
    this.outcome = ClaimOutcome.none,
    this.errorMessage,
  });

  final Reward reward;
  final bool claiming;
  final ClaimOutcome outcome;
  final String? errorMessage;

  RewardDetailState copyWith({
    Reward? reward,
    bool? claiming,
    ClaimOutcome? outcome,
    String? errorMessage,
  }) =>
      RewardDetailState(
        reward: reward ?? this.reward,
        claiming: claiming ?? this.claiming,
        outcome: outcome ?? this.outcome,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [reward, claiming, outcome, errorMessage];
}

class RewardDetailCubit extends Cubit<RewardDetailState> {
  RewardDetailCubit(this._repo, Reward reward)
      : super(RewardDetailState(reward: reward));

  final RewardsRepository _repo;

  /// Counts a view once per open. Failures are silent (best effort).
  Future<void> opened() async {
    if (state.reward.isExpired) return;
    final result = await _repo.view(state.reward.id);
    result.fold((_) {}, (r) => _merge(r));
  }

  /// Registers the claim, then the page opens the reward link.
  /// Returns true when the link should be opened.
  Future<bool> claim() async {
    if (state.claiming) return false;
    if (state.reward.isClaimed) return true; // re-open link, no new claim
    emit(state.copyWith(claiming: true, outcome: ClaimOutcome.none));
    final result = await _repo.claim(state.reward.id);
    return result.fold(
      (f) {
        emit(state.copyWith(claiming: false, errorMessage: f.message));
        return false;
      },
      (r) {
        emit(state.copyWith(
          reward: r.copyWith(isClaimed: true),
          claiming: false,
          outcome: ClaimOutcome.claimed,
        ));
        return true;
      },
    );
  }

  Future<void> shared() async {
    final result = await _repo.share(state.reward.id);
    result.fold((_) {}, (r) => _merge(r));
  }

  void _merge(Reward r) => emit(state.copyWith(
        reward: r.copyWith(isClaimed: r.isClaimed || state.reward.isClaimed),
      ));
}
