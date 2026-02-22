import 'package:flutter/material.dart';

abstract class DialogUtils {
  // A static method to show the non-dismissible loading dialog.
  static void loading(BuildContext context) => showDialog(
    context: context,
    barrierDismissible: false, // Prevents closing by tapping outside the dialog
    builder: (BuildContext context) {
      return const PopScope(
        canPop: false, // Prevents back button dismissal
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    },
  );

  static void close(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }
}
