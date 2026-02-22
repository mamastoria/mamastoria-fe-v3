import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ParentalGateDialog extends StatefulWidget {
  final VoidCallback onSuccess;

  const ParentalGateDialog({super.key, required this.onSuccess});

  @override
  State<ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<ParentalGateDialog> {
  late int _a;
  late int _b;
  late int _answer;
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _generateMathProblem();
  }

  void _generateMathProblem() {
    final random = Random();
    _a = random.nextInt(10) + 1; // 1-10
    _b = random.nextInt(10) + 1; // 1-10
    _answer = _a * _b;
  }

  void _verify(AppLocalizations t) {
    if (_controller.text == _answer.toString()) {
      context.pop(); // Close dialog
      widget.onSuccess();
    } else {
      setState(() {
        _error = t.safetyParentalGateError;
        _controller.clear();
        _generateMathProblem();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(t.safetyParentalGateTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.safetyParentalGatePrompt),
          const SizedBox(height: 16),
          Text(
            t.safetyParentalGateQuestion(_a, _b),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: t.safetyParentalGateInputHint,
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _verify(t),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          child: Text(t.commonCancel),
        ),
        FilledButton(
          onPressed: () => _verify(t),
          child: Text(t.commonVerify),
        ),
      ],
    );
  }
}

class SafetyReminderDialog extends StatelessWidget {
  final VoidCallback onAccept;

  const SafetyReminderDialog({super.key, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(t.safetySafetyReminderTitle),
      icon: const Icon(Icons.security, size: 48, color: Colors.blue),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.safetySafetyReminderHeadline,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _BulletPoint(text: t.safetySafetyReminderBullet1),
            _BulletPoint(text: t.safetySafetyReminderBullet2),
            _BulletPoint(text: t.safetySafetyReminderBullet3),
            const SizedBox(height: 16),
            Text(
              t.safetySafetyReminderFooter,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          child: Text(t.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            context.pop();
            onAccept();
          },
          child: Text(t.commonUnderstandAndContinue),
        ),
      ],
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  const _BulletPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
