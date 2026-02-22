import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';
import 'package:mama_story_flutter/models/subscription/payment_history.dart';
import 'package:mama_story_flutter/repositories/subscription_repository.dart';
import 'package:intl/intl.dart';
import 'package:mama_story_flutter/providers/service/date_filter_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_history_provider.g.dart';

@riverpod
class PaymentHistoryList extends _$PaymentHistoryList {
  SubscriptionRepository get _repo => ref.watch(subscriptionRepositoryProvider);

  bool get _isAllowFetchNextPage =>
      state.value != null && state.requireValue.hasMore && !state.requireValue.isFetchingNextPage;

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  Future<InfiniteQueryState<PaymentHistory>> build() async {
    final filter = ref.watch(paymentDateFilterProvider);
    try {
      final response = await _repo.getPaymentHistory(
        startDate: _formatDate(filter.startDate),
        endDate: _formatDate(filter.endDate),
        cancelToken: ref.cancelToken(),
      );

      final pagination =
          response.meta != null ? Pagination.fromJson(response.meta!) : null;

      return InfiniteQueryState(list: response.data ?? [], previousPagination: pagination);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadNextPage() async {
    if (!_isAllowFetchNextPage) return;

    state = AsyncData(state.requireValue.copyWith(isFetchingNextPage: true));

    final filter = ref.read(paymentDateFilterProvider);
    final nextPage = (state.requireValue.previousPagination?.currentPage ?? 1) + 1;

    try {
      final prev = await _repo.getPaymentHistory(
        page: nextPage,
        startDate: _formatDate(filter.startDate),
        endDate: _formatDate(filter.endDate),
        cancelToken: ref.cancelToken(),
      );
      final pagination =
          prev.meta != null ? Pagination.fromJson(prev.meta!) : null;

      state = AsyncData(
        InfiniteQueryState(
          isFetchingNextPage: false,
          list: [...state.requireValue.list, ...prev.data ?? []],
          previousPagination: pagination,
        ),
      );
    } catch (e) {
      state = AsyncData(state.requireValue.copyWith(isFetchingNextPage: false));
    }
  }
}
