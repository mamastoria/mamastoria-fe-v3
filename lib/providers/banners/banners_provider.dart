
import 'package:mama_story_flutter/models/banners/banner.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'banners_provider.g.dart';

@riverpod
Future<List<Banner>> banners(Ref ref) async {
  // api is deprecated
  return [];
}
