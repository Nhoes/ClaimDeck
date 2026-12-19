import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../features/ads/ads_service.dart';
import '../features/device/data/device_cubit.dart';
import '../features/device/data/device_repository.dart';
import '../features/notifications/push_service.dart';
import '../features/rewards/data/rewards_repository.dart';
import '../features/rewards/presentation/cubit/home_cubit.dart';
import '../features/rewards/presentation/cubit/paged_rewards_cubit.dart';
import '../features/settings/data/app_preferences.dart';
import '../injection_container.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

class ClaimDeckApp extends StatefulWidget {
  const ClaimDeckApp({super.key});

  @override
  State<ClaimDeckApp> createState() => _ClaimDeckAppState();
}

class _ClaimDeckAppState extends State<ClaimDeckApp> {
  late final _router = AppRouter.build();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AppPreferencesCubit(sl(), sl())),
        BlocProvider(
            create: (_) => DeviceCubit(
                  sl<DeviceRepository>(),
                  onSettings: sl<AdsService>().configure,
                  pushTokenChanged: sl<PushService>().tokenChanged,
                )..bootstrap()),
      ],
      child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
        builder: (context, prefs) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (c) => c.l10n.appName,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: prefs.themeMode,
          locale: prefs.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: _router,
          builder: (context, child) =>
              _DeviceGate(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}

/// Holds the UI on a splash until the device has an API token, then provides
/// the app-wide reward lists (Home + History).
class _DeviceGate extends StatelessWidget {
  const _DeviceGate({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceCubit, DeviceState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, state) {
        switch (state.status) {
          case DeviceStatus.loading:
            return const _Splash();
          case DeviceStatus.failed:
            return _Failed(
              message: state.message,
              onRetry: () => context.read<DeviceCubit>().retry(),
            );
          case DeviceStatus.ready:
            final repo = sl<RewardsRepository>();
            return MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => HomeCubit(repo)..load()),
                // Not lazy: History is ready before the tab is first opened.
                BlocProvider(
                  lazy: false,
                  create: (_) => PagedRewardsCubit(
                    repository: repo,
                    loader: (page) => repo.claimedHistory(page: page),
                    claimedOnly: true,
                  )..refresh(),
                ),
              ],
              child: child,
            );
        }
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset('assets/images/logo.png',
                  width: 128, height: 128),
            ),
            const SizedBox(height: 28),
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                  strokeWidth: 2.6, color: AppColors.gold),
            ),
          ],
        ),
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message, required this.onRetry});
  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_rounded,
                    size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(l10n.connectError,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center),
                if (message != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  style:
                      FilledButton.styleFrom(minimumSize: const Size(180, 50)),
                  onPressed: onRetry,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
