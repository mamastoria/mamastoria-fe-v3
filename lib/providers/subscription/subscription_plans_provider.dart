import 'package:mama_story_flutter/core/extensions/cache_for_extension.dart';
import 'package:mama_story_flutter/models/services/data_list.dart';
import 'package:mama_story_flutter/models/subscription/subscription_plans.dart';
import 'package:mama_story_flutter/repositories/subscription_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_plans_provider.g.dart';

@riverpod
Future<DataList<SubscriptionPlan>> subscriptionPlans(Ref ref) async {
  final repo = ref.watch(subscriptionRepositoryProvider);
  final plans = await repo.getPackages();

  ref.cacheFor();

  return plans;
}
