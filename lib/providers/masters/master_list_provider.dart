import 'package:mama_story_flutter/core/extensions/cache_for_extension.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/models/services/data_list.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'master_list_provider.g.dart';

@riverpod
Future<DataList<Master>> masterList(Ref ref, MasterPath path) async {
  final repo = ref.watch(masterRepositoryProvider);

  final master = repo.getList(path, cancelToken: ref.cancelToken());

  ref.cacheFor();

  return master;
}
