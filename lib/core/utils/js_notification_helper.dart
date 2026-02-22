import 'js_notification_helper_stub.dart' if (dart.library.js) 'js_notification_helper_web.dart';

class JsNotificationHelper {
  static void showNotification(String title, String body) => showJsNotificationImpl(title, body);
  static void requestPermission() => requestJsPermissionImpl();
}
