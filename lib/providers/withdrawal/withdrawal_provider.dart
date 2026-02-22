import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/withdrawal/withdrawal.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/commission/commission_provider.dart';
import 'package:mama_story_flutter/repositories/config_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/repositories/withdrawal_repository.dart';
import 'package:intl/intl.dart';
import 'package:mama_story_flutter/providers/service/date_filter_provider.dart';
import 'package:mama_story_flutter/services/credit_service.dart';

part 'withdrawal_provider.g.dart';

@riverpod
Future<List<Withdrawal>> withdrawalList(Ref ref) async {
  final repo = ref.watch(withdrawalRepositoryProvider);
  final auth = ref.watch(authProvider);
  final userId = auth.value?.user?.idUsers;
  final filter = ref.watch(withdrawalDateFilterProvider);

  if (userId == null) {
    return [];
  }

  String? formatDate(DateTime? date) {
    if (date == null) return null;
    return DateFormat('yyyy-MM-dd').format(date);
  }

  final response = await repo.getWithdrawals(
    userId: userId,
    startDate: formatDate(filter.startDate),
    endDate: formatDate(filter.endDate),
    cancelToken: ref.cancelToken(),
  );

  return response.data ?? [];
}

@Riverpod(keepAlive: true)
class RequestWithdrawalController extends _$RequestWithdrawalController {
  @override
  FutureOr<void> build() {
    ref.keepAlive();
  }

  Future<void> request({
    required int amount,
    required String bankName,
    required String accountNumber,
    required String accountName,
    String? email,
    String? whatsapp,
    String? note,
  }) async {
    // Ambil semua dependency di awal (sebelum async) untuk mencegah error 'disposed'
    final withdrawalRepo = ref.read(withdrawalRepositoryProvider);
    final configRepo = ref.read(configRepositoryProvider);
    final notificationRepo = ref.read(notificationRepositoryProvider);
    final auth = ref.read(authProvider);
    final userId = auth.value?.user?.idUsers;

    if (userId == null) throw Exception('User not logged in');

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      String adminEmail = Env.emailAdmin;
      try {
        final configResponse = await configRepo.getConfig('email_withdrawal');
        if (configResponse.data?.valueConfig?.isNotEmpty ?? false) {
          adminEmail = configResponse.data!.valueConfig!;
        }
      } catch (e) {
        print('Config fetch failed: $e');
      }

      // Hitung nominal Rupiah untuk info catatan
      final rupiahNominal = CreditService.formatRupiah((amount * 16500).toDouble());
      final combinedNote = 'INFO: Pencairan senilai $rupiahNominal.\nCatatan: ${note ?? "-"}';

      await withdrawalRepo.requestWithdrawal({
        'id_user': userId,
        'amount': amount, // TETAP TOKEN (100) AGAR DATABASE AMAN
        'email': adminEmail,
        'status': 'pending',
        'bank_name': bankName,
        'account_number': accountNumber,
        'account_name': accountName,
        'whatsapp': whatsapp,
        'user_email': email,
        'note': combinedNote, // INFO RUPIAH MASUK KE CATATAN AGAR TAMPIL DI EMAIL
      });

      await notificationRepo.create({
        'user_id': userId,
        'type': 'info',
        'title': 'Pengajuan Pencairan Token',
        'message':
            'Pengajuan pencairan token anda sebesar $amount token ($rupiahNominal) sedang diproses.',
      });

      // Refresh data
      ref.invalidate(withdrawalListProvider);
      ref.invalidate(availableCommissionProvider);
    });
  }
}
