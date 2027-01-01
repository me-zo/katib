import 'dart:developer';

import 'package:flutter/foundation.dart';

enum LogType { networkCall, analytics, errorHandler, navigation, all }

class Log {
  static final List<LogType> _logTypesBeingDisplayed = [];

  static bool isBuildWithLogs = kDebugMode;

  static const String line =
      '────────────────────────────────────────────────────────────────────';

  static void initLogger({List<LogType> types = const [LogType.all]}) {
    if (isBuildWithLogs) _logTypesBeingDisplayed.addAll(types);
  }

  static void printWithHeader({String? title, required String text}) async {
    final String header =
        "────────────────────⪢ ⪢ ⪢   ${title ?? "Info"}   ⪡ ⪡ ⪡────────────────────";
    final String finalString = "$header\n$text\n$line\n";
    if (kIsWeb) {
      debugPrintSynchronously(finalString);
    } else {
      log(finalString);
    }
  }

  /// used for logging errors
  static void e(Object? error, {String? title, String? text}) {
    if (!isBuildWithLogs) return;

    printWithHeader(
      title: title ?? "Error",
      text: error is Error
          ? "${text != null ? "Error: $text\n" : ""}"
                "Error Data Type: ${error.runtimeType}"
                "\nError Message: ${error.toString()}"
                "\nError Stacktrace: ${error.stackTrace}"
          : "${text != null ? "Issue: $text\n" : ""}"
                "Issue Data Type: ${error.runtimeType}"
                "\nIssue Message: ${error.toString()}",
    );
  }

  /// used for logging debug messages
  /// Make sure you are calling [initLogger] in main.dart
  static void d(String text, {String? title, required LogType type}) {
    if (!isBuildWithLogs || _logTypesBeingDisplayed.isEmpty) return;

    if (_logTypesBeingDisplayed.contains(type)) {
      printWithHeader(title: type.name, text: text);
    } else if (_logTypesBeingDisplayed.contains(LogType.all)) {
      printWithHeader(title: title, text: text);
    }
  }
}
