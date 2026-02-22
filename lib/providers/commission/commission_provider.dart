import 'package:intl/intl.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/service/date_filter_provider.dart';
import 'package:mama_story_flutter/repositories/commission_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mama_story_flutter/models/commission/commission.dart';
import 'package:mama_story_flutter/repositories/withdrawal_repository.dart';

part 'commission_provider.g.dart';

@riverpod
Future<CommissionResponse> commissionList(Ref ref) async {
  final authState = ref.watch(authProvider);
  final userId = authState.value?.user?.idUsers;
  final filter = ref.watch(commissionDateFilterProvider);

  if (userId == null) {
    return const CommissionResponse(ok: true, data: [], totalCommission: 0.0);
  }

  final repo = ref.watch(commissionRepositoryProvider);

  String? startDate;
  String? endDate;

  if (filter.startDate != null) {
    startDate = DateFormat('yyyy-MM-dd').format(filter.startDate!);
  }
  if (filter.endDate != null) {
    endDate = DateFormat('yyyy-MM-dd').format(filter.endDate!);
  }

  return repo.getCommissions(userId: userId, startDate: startDate, endDate: endDate);
}

@riverpod
Future<double> availableCommission(Ref ref) async {
  final authState = ref.watch(authProvider);
  final userId = authState.value?.user?.idUsers;

  if (userId == null) return 0.0;

  final commissionRepo = ref.watch(commissionRepositoryProvider);
  final withdrawalRepo = ref.watch(withdrawalRepositoryProvider);

  // Ambil total komisi kotor (tanpa filter tanggal)
  final commissionResponse = await commissionRepo.getCommissions(userId: userId);
  final totalComm = commissionResponse.totalCommission ?? 0.0;

  // Ambil total penarikan (tanpa filter tanggal)
  final withdrawalResponse = await withdrawalRepo.getWithdrawals(userId: userId);
  final withdrawalList = withdrawalResponse.data ?? [];
  final totalWithdr = withdrawalList.fold<double>(
    0.0,
    (sum, item) => sum + (item.amount ?? 0).toDouble(),
  );

  return totalComm - totalWithdr;
}
