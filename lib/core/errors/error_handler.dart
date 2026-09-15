import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:katib/core/fixtures/app_keys.dart';

import 'errors.dart';

class ErrorHandler {
  static Future<Either<Failure, T>> handleFuture<T>(
    Future<Either<Failure, T>> Function() func,
  ) async {
    try {
      return await func.call();
    } on Exception catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (e) {
      log(e.toString());
      return Left(
        Failure(
          message: AppKeys.error,
        ),
      );
    }
  }

  static Either<Failure, T> handle<T>(
    Either<Failure, T> Function() func,
  ) {
    try {
      return func.call();
    } on Exception catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (e) {
      return Left(
        Failure(
          message: AppKeys.error,
        ),
      );
    }
  }

  static Failure _mapExceptionToFailure(Exception exception) {
    log(exception.toString());
    return Failure(
      message: AppKeys.error,
    );
  }
}