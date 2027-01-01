import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart';
import 'package:katib/core/helpers/logger.dart';

import 'errors.dart';

class ErrorHandler {
  static const String defaultErrorMessage =
      'An unexpected error occurred. Please try again later.';

  /// handles all exceptions that may happen when calling a Future function [func]
  static Future<Either<Failure, T>> handleFuture<T>(
    Future<Either<Failure, T>> Function() func,
  ) async {
    try {
      return await func();
    } catch (o) {
      return Left(_mapObjectToFailure<T>(o));
    }
  }

  /// handles all exceptions that may happen when calling a function [func]
  static Either<Failure, T> handle<T>(Either<Failure, T> Function() func) {
    try {
      return func();
    } catch (e) {
      return Left(_mapObjectToFailure<T>(e));
    }
  }

  /// Checks for specific codes that require special attention
  /// Then handles the rest based on the HTTP Code level
  static Exception responseException(
    Response response, {
    bool handleClientErrors = true,
    bool handleServerErrors = true,
  }) {
    switch (response.statusCode) {
      case HttpStatus.forbidden:
        return UnauthorizedException(message: response.body);
      case HttpStatus.notFound:
        return NotFoundException(message: response.body);
      default:
        if (handleClientErrors &&
            response.statusCode >= 400 &&
            response.statusCode < 500) {
          return ClientErrorException(
            statusCode: response.statusCode,
            body: response.body,
          );
        } else if (handleServerErrors && response.statusCode >= 500) {
          return ServerErrorException(
            statusCode: response.statusCode,
            body: response.body,
          );
        } else {
          return Exception(
            'UnhandledNetworkException \n\tCode: ${response.statusCode} \n\tbody: ${response.body}',
          );
        }
    }
  }

  /// maps possible exceptions to be shown in the form of a failure message
  static Failure _mapObjectToFailure<T>(Object object) {
    Log.e(
      object,
      text:
          '***${T.toString()}*** is causing a Failure to be returned by an error handler.',
    );
    return switch (object) {
      (Failure f) => f,
      (Error e) => Failure(message: e.toString()),

      // Custom Exceptions with Messages displayed to USER
      (NoInternetException e) => Failure(message: e.message),
      (FailedActionException e) => Failure(message: e.message),
      (UnauthorizedException e) => Failure(message: e.message),
      (NotFoundException e) => Failure(message: e.message),
      (ServerErrorException e) => Failure(message: e.body),
      (ClientErrorException e) => Failure(message: e.body),
      (_) => Failure(message: defaultErrorMessage),
    };
  }
}
