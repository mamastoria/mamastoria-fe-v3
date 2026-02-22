import 'dart:js' as js;

void showJsNotificationImpl(String title, String body) {
  js.context.callMethod('eval', ["new Notification('$title', { body: '$body' });"]);
}

void requestJsPermissionImpl() {
  js.context.callMethod('eval', [
    "if (Notification.permission !== 'granted') { Notification.requestPermission(); }",
  ]);
}
