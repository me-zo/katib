import 'package:flutter/material.dart';
import 'package:katib/core/exports.dart';

class CommonHelper {
  static void showSnackBar(BuildContext context, String messageKey) {
    final resources = Resources.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(resources?.translate(messageKey) ?? messageKey),
      ),
    );
  }

  static void showSnackBarDirect(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}