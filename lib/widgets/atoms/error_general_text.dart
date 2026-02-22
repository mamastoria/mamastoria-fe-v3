import 'package:flutter/material.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ErrorGeneralText extends StatelessWidget {
  const ErrorGeneralText(this.e, this.st, {super.key});

  final Object e;
  final StackTrace st;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Text(t.errorGeneral);
  }
}
