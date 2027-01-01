import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/resources.dart';

class CommonHelper {
  static String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static void showSnackBar(BuildContext context, String messageKey) {
    final resources = Resources.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(resources?.translate(messageKey) ?? messageKey)),
    );
  }

  static void showSnackBarDirect(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  static void vibrateSelection() => HapticFeedback.selectionClick();

  static DateTime get emptyDate => DateTime.parse("0001-01-01T01:01:00.000Z");

  static String get emptyDateString => "0001-01-01T01:01:00.000Z";
}
