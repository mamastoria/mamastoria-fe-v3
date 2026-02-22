import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:resend/resend.dart';

class ResendRepository {
  final Resend _resend;

  ResendRepository() : _resend = Resend(apiKey: Env.resendApiKey);

  Future<void> sendEmail({required String subject, required String html}) async {
    try {
      await _resend.sendEmail(
        from: 'MamaStoria Notification <${Env.resendSenderEmail}>',
        to: [Env.resendRecipientEmail],
        subject: subject,
        html: html,
      );
    } catch (e) {
      // Log error but don't crash app flow
      rethrow;
    }
  }
}

final resendRepositoryProvider = Provider<ResendRepository>((ref) {
  return ResendRepository();
});
