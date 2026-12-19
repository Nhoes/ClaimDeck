import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/home_cubit.dart';
import '../cubit/paged_rewards_cubit.dart';
import '../pages/home_page.dart';
import 'reward_widgets.dart';

/// Pull-to-refresh, infinite-scroll list of rewards.
class PagedRewardList extends StatefulWidget {
  const PagedRewardList({
    super.key,
    required this.heroPrefix,
    required this.empty,
    this.header,
  });

  final String heroPrefix;
  final Widget empty;
  final Widget Function(BuildContext context, PagedRewardsState state)? header;

  @override
  State<PagedRewardList> createState() => _PagedRewardListState();
}

class _PagedRewardListState extends State<PagedRewardList> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (_controller.position.extentAfter < 400) {
      context.read<PagedRewardsCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PagedRewardsCubit, PagedRewardsState>(
      listenWhen: (a, b) =>
          b.failure != null && b.items.isNotEmpty && a.failure != b.failure,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.loadMoreFailed))),
      builder: (context, state) {
        final cubit = context.read<PagedRewardsCubit>();
        Widget body;
        if (state.status == LoadStatus.initial ||
            (state.status == LoadStatus.loading && state.items.isEmpty)) {
          body = const SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(child: RewardListSkeleton(count: 7)),
          );
        } else if (state.status == LoadStatus.failure && state.items.isEmpty) {
          body = SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorView(failure: state.failure, onRetry: cubit.refresh),
          );
        } else if (state.items.isEmpty) {
          body = SliverFillRemaining(hasScrollBody: false, child: widget.empty);
        } else {
          body = SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            sliver: SliverList.builder(
              itemCount: state.items.length + 1,
              itemBuilder: (context, i) {
                if (i == state.items.length) {
                  return state.hasMore
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox(height: 8);
                }
                final r = state.items[i];
                final tag = '${widget.heroPrefix}-${r.id}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RewardTile(
                    reward: r,
                    heroTag: tag,
                    onTap: () => openReward(context, r, tag),
                  ),
                );
              },
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: CustomScrollView(
            controller: _controller,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (widget.header != null)
                SliverToBoxAdapter(child: widget.header!(context, state)),
              body,
            ],
          ),
        );
      },
    );
  }
}
