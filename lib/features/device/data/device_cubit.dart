import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'device_repository.dart';

enum DeviceStatus { loading, ready, failed }

class DeviceState extends Equatable {
  const DeviceState(this.status, {this.message});
  final DeviceStatus status;
  final String? message;

  @override
  List<Object?> get props => [status, message];
}

/// Gates the app until the device has a token. A cached token lets the app
/// open immediately while a refresh registration runs in the background.
class DeviceCubit extends Cubit<DeviceState> {
  DeviceCubit(
    this._repo, {
    required void Function(Map<String, dynamic>? settings) onSettings,
    Stream<void> pushTokenChanged = const Stream.empty(),
  })  : _onSettings = onSettings,
        super(const DeviceState(DeviceStatus.loading)) {
    // Re-register so the API always has the current push token.
    _tokenSub = pushTokenChanged.listen((_) => _repo.register());
  }

  final DeviceRepository _repo;
  final void Function(Map<String, dynamic>? settings) _onSettings;
  late final StreamSubscription<void> _tokenSub;

  Future<void> bootstrap() async {
    final cached = _repo.cachedSession();
    if (cached != null) {
      _onSettings(cached.settings);
      emit(const DeviceState(DeviceStatus.ready));
    }
    final result = await _repo.register();
    result.fold(
      (f) {
        if (cached == null) {
          emit(DeviceState(DeviceStatus.failed, message: f.message));
        }
      },
      _registered,
    );
  }

  Future<void> retry() async {
    emit(const DeviceState(DeviceStatus.loading));
    final result = await _repo.register();
    result.fold(
      (f) => emit(DeviceState(DeviceStatus.failed, message: f.message)),
      _registered,
    );
  }

  void _registered(DeviceSession session) {
    _onSettings(session.settings);
    emit(const DeviceState(DeviceStatus.ready));
  }

  @override
  Future<void> close() async {
    await _tokenSub.cancel();
    return super.close();
  }
}
