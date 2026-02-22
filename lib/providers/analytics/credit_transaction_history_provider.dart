import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mama_story_flutter/models/analytics/transaction_history_item.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:mama_story_flutter/providers/service/date_filter_provider.dart';

final creditTransactionHistoryProvider =
    AsyncNotifierProvider<
      CreditTransactionHistoryNotifier,
      InfiniteQueryState<TransactionHistoryItem>
    >(CreditTransactionHistoryNotifier.new);

class CreditTransactionHistoryNotifier
    extends AsyncNotifier<InfiniteQueryState<TransactionHistoryItem>> {
  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  Future<InfiniteQueryState<TransactionHistoryItem>> build() async {
    final filter = ref.watch(paymentDateFilterProvider);
    return _fetchPage(startDate: filter.startDate, endDate: filter.endDate);
  }

  Future<void> loadNextPage() async {
    final current = state.value;
    if (current == null) return;
    if (!current.hasMore || current.isFetchingNextPage) return;

    state = AsyncData(current.copyWith(isFetchingNextPage: true));

    final filter = ref.read(paymentDateFilterProvider);
    final nextPage = (current.previousPagination?.currentPage ?? 1) + 1;

    try {
      final nextState = await _fetchPage(
        page: nextPage,
        startDate: filter.startDate,
        endDate: filter.endDate,
      );
      state = AsyncData(
        current.copyWith(
          isFetchingNextPage: false,
          list: [...current.list, ...nextState.list],
          previousPagination: nextState.previousPagination,
        ),
      );
    } catch (e) {
      state = AsyncData(current.copyWith(isFetchingNextPage: false));
    }
  }

  Future<InfiniteQueryState<TransactionHistoryItem>> _fetchPage({
    int? page,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final dio = ref.read(apiClientProvider);

      // Build query parameters, exclude null values
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (startDate != null) queryParams['start_date'] = _formatDate(startDate);
      if (endDate != null) queryParams['end_date'] = _formatDate(endDate);

      final response = await dio.get(
        '/api/v1/analytics/history',
        queryParameters: queryParams,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      final data = (response.data['data'] as List<dynamic>? ?? [])
          .map((item) => TransactionHistoryItem.fromJson(item as Map<String, dynamic>))
          .toList();
      final meta = response.data['meta'] as Map<String, dynamic>?;
      final pagination = meta != null ? Pagination.fromJson(meta) : null;

      return InfiniteQueryState(list: data, previousPagination: pagination);
    } catch (e) {
      print('Error fetching transaction history: $e');
      rethrow;
    }
  }
}
