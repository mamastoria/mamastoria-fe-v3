import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'logout_provider.g.dart';

@Riverpod(keepAlive: true)
class LogoutController extends _$LogoutController {
  @override
  int build() {
    return 0;
  }

  void triggerLogout() {
    state++;
  }
}
