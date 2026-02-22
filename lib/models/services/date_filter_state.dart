import 'package:freezed_annotation/freezed_annotation.dart';

part 'date_filter_state.freezed.dart';

@freezed
abstract class DateFilterState with _$DateFilterState {
  const factory DateFilterState({DateTime? startDate, DateTime? endDate}) = _DateFilterState;
}
