import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../features/ads/ad_widgets.dart';
import '../../features/ads/ads_service.dart';
import '../../features/notifications/push_service.dart';
import '../../features/rewards/presentation/cubit/home_cubit.dart';
import '../../features/settings/presentation/update_prompt.dart';
import '../../injection_container.dart';

/// Bottom navigation: Home, History, Settings.
class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late final StreamSubscription<void> _pushSub;

  @override
  void initState() {
    super.initState();
    _pushSub = sl<PushService>().opened.listen((_) {
      if (!mounted) return;
      widget.shell.goBranch(0, initialLocation: true);
      context.read<HomeCubit>().load();
    });
    // Quiet update check once per launch; shows a dialog only if needed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) checkForUpdate(context, silent: true);
      sl<AdsService>().gatherConsent();
    });
  }

  @override
  void dispose() {
    _pushSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shell = widget.shell;
    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        const BannerAdSlot(),
        NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_outlined),
              selectedIcon: const Icon(Icons.history_rounded),
              label: l10n.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ]),
    );
  }
}
