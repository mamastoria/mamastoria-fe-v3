import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart'
    show NotificationData, NotificationStatus, NotificationTarget;
import 'package:open_filex/open_filex.dart';

class NotificationUtil {
  const NotificationUtil(this.notification);

  final NotificationData notification;

  NotificationTarget? getTarget() => switch (notification.status) {
    NotificationStatus.download => NotificationTarget(
      action: () async {
        if (notification.download == null) throw ArgumentError("Need Download Object");
        await OpenFilex.open(notification.download!.filePath);
      },
    ),

    NotificationStatus.success => NotificationTarget(
      location: ReviewDraftRoute(comicId: notification.comicId!).location,
    ),

    NotificationStatus.engagement || NotificationStatus.recommendation => NotificationTarget(
      location: ComicDetailRoute(comicId: notification.comicId!).location,
    ),

    _ => null,
  };
}
