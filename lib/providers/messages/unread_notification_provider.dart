import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mama_story_flutter/dataconnect_generated/generated.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'unread_notification_provider.g.dart';

@Riverpod(keepAlive: true)
class UnreadNotificationCount extends _$UnreadNotificationCount with WidgetsBindingObserver {
  StreamSubscription? _subscription;

  @override
  Future<int> build() async {
    // Check if user is authenticated
    final auth = await ref.watch(authProvider.future);
    final isAuthenticated = auth.accessToken != null && auth.accessToken!.isNotEmpty;

    if (!isAuthenticated) {
      return 0;
    }

    // 1. Setup Observer untuk deteksi saat user kembali ke aplikasi (untuk testing manual SQL)
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));

    // 2. Setup GraphQL Listener (Hanya terpicu jika insert via App/Data Connect)
    _setupRealtimeTrigger();

    // 3. Ambil data awal dari REST API
    return await _fetchFromRest();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Trik untuk testing manual: Begitu kamu pindah window dari SQL Console balek ke App,
    // aplikasi akan langsung sadar dan update angkanya secara otomatis.
    if (state == AppLifecycleState.resumed) {
      syncWithServer();
    }
  }

  void _setupRealtimeTrigger() {
    try {
      final connector = NotificationsConnector.instance;
      final queryRef = connector.notificationCount().ref();

      _subscription?.cancel();
      _subscription = queryRef.subscribe().listen((result) {
        syncWithServer();
      }, onError: (_) {});

      ref.onDispose(() => _subscription?.cancel());
    } catch (e) {
      debugPrint('GraphQL Setup Failed: $e');
    }
  }

  Future<int> _fetchFromRest() async {
    try {
      final repo = ref.read(notificationRepositoryProvider);
      final response = await repo.getUnreadCount();
      final data = response.data;

      int count = 0;
      if (data is int)
        count = data;
      else if (data is Map<String, dynamic>) {
        count =
            (data['total'] as int?) ??
            (data['unread_count'] as int?) ??
            (data['count'] as int?) ??
            0;
      }
      return count;
    } catch (e) {
      return state.value ?? 0;
    }
  }

  Future<void> syncWithServer() async {
    final newCount = await _fetchFromRest();
    if (newCount != state.value) {
      state = AsyncData(newCount);
    }
  }

  void increment() => state = AsyncData((state.value ?? 0) + 1);
  void decrement() {
    if (state.hasValue && state.value! > 0) state = AsyncData(state.value! - 1);
  }

  void reset() => state = const AsyncData(0);
}
