import 'package:mama_story_flutter/models/services/date_filter_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'date_filter_provider.g.dart';

@riverpod
class PaymentDateFilter extends _$PaymentDateFilter {
  @override
  DateFilterState build() => const DateFilterState();

  void setFilter(DateTime? start, DateTime? end) {
    state = state.copyWith(startDate: start, endDate: end);
  }

  void clear() {
    state = const DateFilterState();
  }
}

@riverpod
class CommissionDateFilter extends _$CommissionDateFilter {
  @override
  DateFilterState build() => const DateFilterState();

  void setFilter(DateTime? start, DateTime? end) {
    state = state.copyWith(startDate: start, endDate: end);
  }

  void clear() {
    state = const DateFilterState();
  }
}

@riverpod
class WithdrawalDateFilter extends _$WithdrawalDateFilter {
  @override
  DateFilterState build() => const DateFilterState();

  void setFilter(DateTime? start, DateTime? end) {
    state = state.copyWith(startDate: start, endDate: end);
  }

  void clear() {
    state = const DateFilterState();
  }
}
