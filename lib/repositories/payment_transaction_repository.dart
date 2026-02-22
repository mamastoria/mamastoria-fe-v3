import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_transaction_repository.g.dart';

@RestApi(baseUrl: '/api/v1/')
abstract class PaymentTransactionRepository {
  factory PaymentTransactionRepository(Dio dio) = _PaymentTransactionRepository;

  @POST('payment-transactions')
  Future<BaseResponse> create(@Body() Map<String, dynamic> body);
}

@Riverpod(keepAlive: true)
PaymentTransactionRepository paymentTransactionRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return PaymentTransactionRepository(dio);
}
