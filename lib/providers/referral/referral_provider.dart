import 'package:mama_story_flutter/models/referral/referral.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/repositories/referral_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'referral_provider.g.dart';

@riverpod
Future<List<Referral>> referralList(Ref ref) async {
  final profile = await ref.watch(profileProvider.future);
  final userId = profile.idUsers;

  if (userId == null) return [];

  final repo = ref.watch(referralRepositoryProvider);
  // Using cancelToken from ref isn't directly available in functional provider easily without extension,
  // but we can just skip it or used ref.cancelToken() if extension is imported.
  // We'll import the extension.

  final response = await repo.getReferrals(userId: userId);
  return response.data ?? [];
}
