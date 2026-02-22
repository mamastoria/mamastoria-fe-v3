import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/models/authentication/login.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';

final loginMutation = Mutation();
final logoutMutation = Mutation();

Future<void> doLogin(MutationTarget ref, LoginBody body) async =>
    await loginMutation.run(ref, (ctx) async {
      final notifier = ctx.get(authProvider.notifier);
      await notifier.login(body);
    });

Future<void> doLogout(MutationTarget ref) async => await logoutMutation.run(ref, (ctx) async {
  final notifier = ctx.get(authProvider.notifier);
  await notifier.logout();
});
