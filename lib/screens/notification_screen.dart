import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/utils/assets.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/providers/messages/paginated_notification_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/notification_item.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  static final scrollControllerProvider = Provider.autoDispose((Ref ref) {
    final controller = ScrollController();

    void onScrollListener() {
      final maxScroll = controller.position.maxScrollExtent;
      final currentScroll = controller.position.pixels;
      const delta = 200.0;

      if (maxScroll - currentScroll <= delta) {
        final notifier = paginatedNotificationProvider.notifier;
        ref.read(notifier).loadNextPage();
      }
    }

    ref.onDispose(() {
      controller
        ..removeListener(onScrollListener)
        ..dispose();
    });

    controller.addListener(onScrollListener);

    return controller;
  });

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  static const _provider = paginatedNotificationProvider;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: ColorScheme.of(context).surface),
      child: SafeArea(
        child: Consumer(
          builder: (context, ref, child) {
            final asyncNotifications = ref.watch(_provider);
            final scrollController = ref.watch(NotificationScreen.scrollControllerProvider);

            return RefreshIndicator(
              onRefresh: () => _refreshNotifications(ref),
              child: CustomScrollView(
                controller: scrollController,
                slivers: [
                  SliverAppBar(
                    title: Text(AppLocalizations.of(context)!.notificationTitle, style: TextTheme.of(context).headlineSmall),
                    centerTitle: false,
                    surfaceTintColor: Colors.transparent,
                    backgroundColor: Colors.transparent,
                    actions: [
                      TextButton(
                        onPressed: () {
                          ref.read(paginatedNotificationProvider.notifier).markAllAsRead();
                        },
                        child: Text(AppLocalizations.of(context)!.notificationMarkAllRead),
                      ),
                    ],
                  ),

                  asyncNotifications.when(
                    data: (notifications) {
                      return notifications.list.isNotEmpty
                          ? _buildNotificationList(notifications.list)
                          : _buildEmptyState(context);
                    },
                    error: (e, st) => _buildEmptyState(context),
                    loading: _buildNotificationListSkeleton,
                  ),

                  Consumer(
                    builder: (context, ref, child) {
                      final isFetchingNextPage = ref.watch(
                        paginatedNotificationProvider.select(
                          (data) => data.value != null && data.value!.isFetchingNextPage,
                        ),
                      );

                      if (!isFetchingNextPage) {
                        return const SliverToBoxAdapter(child: SizedBox.square(dimension: 1));
                      }

                      return _buildNotificationListSkeleton();
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(AssetUtil.getIconPath('EmptyNotification')),
            const SizedBox(height: 20),
            Text(AppLocalizations.of(context)!.notificationEmpty, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.notificationEmptySubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(List<Notif> list) {
    return SliverList.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final notif = list[index];
        return NotificationItem(notification: notif);
      },
    );
  }

  Widget _buildNotificationListSkeleton() {
    return SliverList.builder(
      itemCount: 5,
      itemBuilder: (context, index) => const AppShimmer(
        child: ListTile(
          isThreeLine: true,
          leading: Skeleton(height: 40, width: 40, radius: 40),
          title: Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sibling),
            child: Skeleton(height: FontSize.lg, width: double.infinity),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sibling,
            children: [
              Skeleton(height: FontSize.base, width: double.infinity),
              FractionallySizedBox(
                widthFactor: 0.76,
                child: Skeleton(height: FontSize.base, width: double.infinity),
              ),
              FractionallySizedBox(
                widthFactor: 0.3,
                child: Skeleton(height: FontSize.sm, width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future _refreshNotifications(WidgetRef ref) => ref.refresh(paginatedNotificationProvider.future);
}
