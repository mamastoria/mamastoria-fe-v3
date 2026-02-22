import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/models/services/data_list.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'master_repository.g.dart';

@JsonEnum(fieldRename: FieldRename.kebab, alwaysCreate: true)
enum MasterPath {
  genres,
  bg,
  chars,
  styles;

  @override
  toString() => _$MasterPathEnumMap[this]!;
}

@RestApi(baseUrl: '/api/v1/')
abstract class MasterRepository {
  factory MasterRepository(Dio dio) = _MasterRepository;

  @GET('{path}')
  Future<DataList<Master>> getList(
    @Path() MasterPath path, {
    @CancelRequest() required CancelToken cancelToken,
  });
}

@riverpod
MasterRepository masterRepository(Ref ref) {
  final dio = ref.watch(apiClientProvider);
  return MasterRepository(dio);
}
