import 'package:mama_story_flutter/models/subscription/subscription_plans.dart';
import 'package:mama_story_flutter/repositories/subscription_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_packages_provider.g.dart';

@riverpod
Future<List<SubscriptionPlan>> subscriptionPackages(Ref ref) async {
  final repo = ref.watch(subscriptionRepositoryProvider);
  try {
    final response = await repo.getPackages();
    if (response.list.isNotEmpty) {
      return response.list;
    }
  } catch (e) {
    // Silently fail and use fallback data
  }

  // Fallback Mock Data matching the UI design
  return [
    const SubscriptionPlan(
      id: 1,
      name: "Package 1",
      slug: "package-1",
      publishQuota: 20,
      price: 16500,
    ),
    const SubscriptionPlan(
      id: 2,
      name: "Package 2",
      slug: "package-2",
      publishQuota: 50,
      price: 39600,
    ),
    const SubscriptionPlan(
      id: 3,
      name: "Package 3",
      slug: "package-3",
      publishQuota: 100,
      price: 61600,
    ),
    const SubscriptionPlan(
      id: 4,
      name: "Package 4",
      slug: "package-4",
      publishQuota: 200,
      price: 124700,
    ),
  ];
}
