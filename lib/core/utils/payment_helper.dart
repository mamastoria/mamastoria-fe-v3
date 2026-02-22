import 'package:mama_story_flutter/core/utils/payment_helper_stub.dart'
    if (dart.library.js) 'package:mama_story_flutter/core/utils/payment_helper_web.dart';

class PaymentHelper {
  static void loadJokulCheckout(String url) => PaymentHelperImpl.loadJokulCheckout(url);
}
