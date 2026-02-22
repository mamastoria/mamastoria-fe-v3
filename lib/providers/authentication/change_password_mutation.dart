import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/core/utils/json_helpers.dart';
import 'package:mama_story_flutter/models/authentication/change_password.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/providers/service/authless_api_client_provider.dart';

final changePasswordMutation = Mutation();

Future<BaseResponse?> doChangePassword(
  MutationTarget ref, {
  required ChangePasswordBody body,
}) async => await changePasswordMutation.run(ref, (ctx) async {
  final api = ctx.get(authlessApiClientProvider);

  final response = await api.post('/password/reset-password', data: body.toJson());

  return BaseResponse.fromJson(response.data, noopFromJson);
});
