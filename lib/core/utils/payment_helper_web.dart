// ignore: avoid_web_libraries_in_flutter
import 'dart:js' as js;

class PaymentHelperImpl {
  static void loadJokulCheckout(String url) {
    js.context.callMethod('loadJokulCheckout', [url]);
  }
}
