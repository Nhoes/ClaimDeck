import 'package:device_info_plus/device_info_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'core/network/network_info.dart';
import 'core/services/link_service.dart';
import 'core/services/reminder_service.dart';
import 'core/services/storage_service.dart';
import 'features/ads/ads_service.dart';
import 'features/device/data/device_repository.dart';
import 'features/notifications/push_service.dart';
import 'features/rewards/data/rewards_repository.dart';
import 'features/settings/data/update_repository.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  final packageInfo = await PackageInfo.fromPlatform();
  final reminders = ReminderService();
  await reminders.init();
  final push = PushService(prefs);
  await push.init();

  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<PackageInfo>(packageInfo)
    ..registerSingleton<ReminderService>(reminders)
    ..registerSingleton<PushService>(push)
    ..registerSingleton<AdsService>(AdsService())
    ..registerLazySingleton<NetworkInfo>(
        () => NetworkInfoImpl(InternetConnection()))
    ..registerLazySingleton<DioClient>(() => DioClient(sl()))
    ..registerLazySingleton<LinkService>(
        () => LinkService(InAppReview.instance))
    ..registerLazySingleton<StorageService>(StorageService.new)
    ..registerLazySingleton<DeviceRepository>(
      () => DeviceRepository(
        dio: sl(),
        prefs: sl(),
        deviceInfo: DeviceInfoPlugin(),
        packageInfo: sl(),
        networkInfo: sl(),
        pushToken: push.token,
      ),
    )
    ..registerLazySingleton<RewardsRepository>(
      () => RewardsRepository(dio: sl(), networkInfo: sl(), prefs: sl()),
    )
    ..registerLazySingleton<UpdateRepository>(
      () => UpdateRepository(dio: sl(), networkInfo: sl(), packageInfo: sl()),
    );
}
