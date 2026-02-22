import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_plans.freezed.dart';
part 'subscription_plans.g.dart';

@freezed
abstract class SubscriptionPlans with _$SubscriptionPlans {
  @JsonSerializable(createJsonKeys: true)
  const factory SubscriptionPlans({@JsonKey(name: 'data') required List<SubscriptionPlan> list}) =
      _SubscriptionPlans;

  factory SubscriptionPlans.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPlansFromJson(json);
}

typedef SubscriptionPlansJsonKeys = _$SubscriptionPlansJsonKeys;

@freezed
abstract class SubscriptionPlan with _$SubscriptionPlan {
  const factory SubscriptionPlan({
    @JsonKey(readValue: _readId) int? id,
    String? name,
    String? slug,
    int? price,
    int? publishQuota,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _SubscriptionPlan;

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) => _$SubscriptionPlanFromJson(json);
}

Object? _readId(Map<dynamic, dynamic> json, String key) {
  return json['id'] ?? json['packageId'];
}
