import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_downloader/flutter_downloader.dart';

import 'package:path_provider/path_provider.dart';
import 'video_save_mobile.dart';


@pragma('vm:entry-point')
void downloadCallback(String id, int status, int progress) {
  final SendPort? send = IsolateNameServer.lookupPortByName('downloader_send_port');
  send?.send([id, status, progress]);
}

class _DownloadManager {
  static final _DownloadManager _instance = _DownloadManager._internal();
  factory _DownloadManager() => _instance;

  _DownloadManager._internal();

  final ReceivePort _port = ReceivePort();
  final StreamController<List<dynamic>> _controller = StreamController.broadcast();
  bool _initialized = false;

  void init() {
    if (_initialized) return;

    // Clean up just in case
    IsolateNameServer.removePortNameMapping('downloader_send_port');

    final bool isSuccess = IsolateNameServer.registerPortWithName(
      _port.sendPort,
      'downloader_send_port',
    );

    if (isSuccess) {
      _port.listen((dynamic data) {
        _controller.add(data as List<dynamic>);
      });
      FlutterDownloader.registerCallback(downloadCallback);
      _initialized = true;
    }
  }

  Stream<List<dynamic>> get stream => _controller.stream;
}

class FileDownload {
  FileDownload(Dio dio, {required String url, String? fileName})
    : _url = url,
      _fileName = fileName {
    _DownloadManager().init();
  }

  final String _url;
  final String? _fileName;
  String? _taskId;
  StreamSubscription? _subscription;

  Future<void> startDownload({
    void Function(double)? onProgress,
    void Function(String filePath)? onSuccess,
    void Function(String error)? onError,
  }) async {
    final Completer<void> completer = Completer<void>();
    final filePath = await _getFilePath();
    final savedDir = File(filePath).parent.path;
    final filename = File(filePath).uri.pathSegments.last;

    // Android 10+ (scoped storage): NO permission needed to save files to Downloads folder.
    // DO NOT request Permission.storage / READ_MEDIA_IMAGES / READ_MEDIA_VIDEO here —
    // those cause a wrong "allow access to photos/videos" dialog and are not needed.
    //
    // Only ensure the directory exists (it always exists on Android public Downloads).
    final dir = Directory(savedDir);
    if (!dir.existsSync()) {
      try {
        dir.createSync(recursive: true);
      } catch (_) {
        // Directory may already exist or be a system-managed path
      }
    }

    _subscription = _DownloadManager().stream.listen((data) async {
      String id = data[0] as String;
      int status = data[1] as int;
      int progress = data[2] as int;

      if (_taskId != null && id == _taskId) {
        onProgress?.call(progress / 100);

        if (status == DownloadTaskStatus.complete.index || status == 3) {
          // Once downloaded to temp, move it to public Downloads folder using our native MethodChannel
          // This ensures it works on Android 10+ (Scoped Storage) without permissions.
          try {
            final fileName = File(filePath).uri.pathSegments.last;
            await saveVideoFile(
              null,
              fileName,
              filePath: filePath,
              // Note: localized titles and bodies are ideally passed from UI, 
              // but here we use generic fallbacks which native will handle.
            );
            onSuccess?.call(filePath);
          } catch (e) {
            debugPrint("Failed to move file to public Downloads: $e");
            onSuccess?.call(filePath); // Still return temp path as fallback
          }

          if (!completer.isCompleted) completer.complete();
          _subscription?.cancel(); // Done
        } else if (status == DownloadTaskStatus.failed.index || status == 4) {
          onError?.call("Download failed");
          if (!completer.isCompleted) completer.completeError("Download failed");
          _subscription?.cancel();
        } else if (status == DownloadTaskStatus.canceled.index || status == 5) {
          if (!completer.isCompleted) completer.completeError("Download canceled");
          _subscription?.cancel();
        }
      }
    });

    try {
      _taskId = await FlutterDownloader.enqueue(
        url: _url,
        savedDir: savedDir,
        fileName: filename,
        showNotification: true,
        openFileFromNotification: true,
        saveInPublicStorage: false, // false = pakai direct path, tidak pakai MediaStore API
        // (MediaStore API = yang menyebabkan popup "izin foto/video" di Android 13+)
      );
    } catch (e) {
      onError?.call(e.toString());
      if (!completer.isCompleted) completer.completeError(e);
      _subscription?.cancel();
    }

    return completer.future;
  }

  void cancel() {
    if (_taskId != null) {
      FlutterDownloader.cancel(taskId: _taskId!);
    }
    _subscription?.cancel();
  }

  Future<Directory> _getExtStorageOrDownloadsDir() async {
    if (Platform.isAndroid) {
      // Use temporary directory for intermediate download on Android
      return await getTemporaryDirectory();
    } else {
      final downloadsDir = await getDownloadsDirectory();
      return downloadsDir ?? await getApplicationDocumentsDirectory();
    }
  }

  Future<String> _getFilePath() async {
    final Directory dir = await _getExtStorageOrDownloadsDir();

    String filename;
    if (_fileName != null && _fileName.isNotEmpty) {
      filename = _fileName;
    } else {
      final uri = Uri.parse(_url);
      filename = uri.pathSegments.lastWhere(
        (segment) => segment.isNotEmpty,
        orElse: () => 'download',
      );
      filename = Uri.decodeComponent(filename);
    }

    return "${dir.path}/$filename";
  }
}
