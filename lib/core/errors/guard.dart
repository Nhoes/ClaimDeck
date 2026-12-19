import 'package:dartz/dartz.dart';

import '../network/network_info.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Runs a remote call and converts typed exceptions into [Failure]s.
Future<Either<Failure, T>> guardRemote<T>(
  NetworkInfo networkInfo,
  Future<T> Function() action,
) async {
  if (!await networkInfo.isConnected) return const Left(NetworkFailure());
  try {
    return Right(await action());
  } on UnauthorizedException catch (e) {
    return Left(UnauthorizedFailure(e.message));
  } on NotFoundException catch (e) {
    return Left(NotFoundFailure(e.message));
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message, statusCode: e.statusCode));
  } on NetworkException catch (e) {
    return Left(NetworkFailure(e.message));
  } catch (e) {
    return Left(UnknownFailure(e.toString()));
  }
}
