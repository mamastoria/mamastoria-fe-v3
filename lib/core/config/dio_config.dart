import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:mama_story_flutter/core/constants/network_constants.dart';

/// Base Dio configuration for HTTP client
///
/// Uses reasonable timeout values to prevent hanging connections
/// and memory leaks. Timeouts are configured via NetworkConstants
/// for easy adjustment across the application.
final baseOptions = BaseOptions(
  baseUrl: Env.baseUrl,
  contentType: ContentType.json.toString(),
  connectTimeout: NetworkConstants.connectTimeout,
  sendTimeout: NetworkConstants.sendTimeout,
  receiveTimeout: NetworkConstants.receiveTimeout,
);
