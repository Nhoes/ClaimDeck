import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../injection_container.dart';
import '../../data/rewards_repository.dart';
import '../cubit/paged_rewards_cubit.dart';
import '../widgets/paged_reward_list.dart';

/// Every active reward (`GET /posts`), paginated.
class MoreRewardsPage extends StatelessWidget {
  const MoreRewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final repo = sl<RewardsRepository>();
        return PagedRewardsCubit(
          repository: repo,
          loader: (page) => repo.active(page: page),
        )..refresh();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.moreRewards)),
        body: PagedRewardList(
          heroPrefix: 'more',
          empty: MessageView(
            icon: Icons.card_giftcard_rounded,
            title: context.l10n.emptyRewardsTitle,
            body: context.l10n.emptyRewardsBody,
          ),
        ),
      ),
    );
  }
}
