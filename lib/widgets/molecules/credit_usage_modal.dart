import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/repositories/commission_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/screens/comic_souvenir_order_screen.dart';
import 'package:mama_story_flutter/core/service/video_save.dart';
import 'package:dio/dio.dart';
import 'package:mama_story_flutter/providers/comics/comic_detail_provider.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

import 'package:mama_story_flutter/providers/comics/review_comic_draft_provider.dart';

import 'package:mama_story_flutter/services/comic_processing_service.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/services/notification_message_service.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class CreditUsageModal extends ConsumerStatefulWidget {
  final int? comicId;
  final String? pdfUrl;
  final int? authorId;

  const CreditUsageModal({super.key, this.comicId, this.pdfUrl, this.authorId});

  static void show(BuildContext context, {int? comicId, String? pdfUrl, int? authorId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      isDismissible: false, // Prevent accidental close
      enableDrag: false,    // Prevent accidental close
      backgroundColor: Colors.transparent,
      builder: (context) => CreditUsageModal(comicId: comicId, pdfUrl: pdfUrl, authorId: authorId),
    );
  }

  @override
  ConsumerState<CreditUsageModal> createState() => _CreditUsageModalState();
}

class _CreditUsageModalState extends ConsumerState<CreditUsageModal> {
  bool _isLoading = false;
  double _progress = 0.0;
  String _progressMessage = "Processing...";

  // Rotating messages for long processes
  Timer? _messageTimer;
  String? _rotatingMessage;

  // Cancel token for download requests
  CancelToken? _downloadCancelToken;

  List<String> _getHdLoadingMessages(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return [
      t.loadingHdMessage1,
      t.loadingHdMessage2,
      t.loadingHdMessage3,
      t.loadingHdMessage4,
      t.loadingHdMessage5,
      t.loadingHdMessage6,
      t.loadingHdMessage7,
      t.loadingHdMessage8,
      t.loadingHdMessage9,
    ];
  }

  List<String> _getStandardLoadingMessages(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return [
      t.loadingStandardMessage1,
      t.loadingStandardMessage2,
      t.loadingStandardMessage3,
      t.loadingStandardMessage4,
      t.loadingStandardMessage5,
    ];
  }

  double _creditCost(String action) => CreditService.getCreditRequirement(action);

  @override
  void initState() {
    super.initState();
    // Automatically refresh profile to get the latest kredit when modal opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authProvider.notifier).refreshUserProfile();
      }
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _downloadCancelToken?.cancel('Widget disposed');
    super.dispose();
  }

  void _startMessageRotation(List<String> messages) {
    if (messages.isEmpty) return;
    _messageTimer?.cancel();
    var index = 0;
    _rotatingMessage = messages.first;
    _messageTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      index = (index + 1) % messages.length;
      if (mounted) {
        setState(() => _rotatingMessage = messages[index]);
      }
    });
  }

  void _stopMessageRotation() {
    _messageTimer?.cancel();
    _messageTimer = null;
    if (mounted) {
      setState(() => _rotatingMessage = null);
    }
  }

  Future<void> _deductCredit(
    BuildContext context,
    WidgetRef ref,
    double amount,
    String description,
    int? commissionUserId,
  ) async {
    final t = AppLocalizations.of(context)!;
    final profileRepo = ref.read(profileRepositoryProvider);
    try {
      await ref
          .read(authProvider.notifier)
          .updateCredit(
            amount: amount,
            description: description,
            repo: profileRepo,
            type: 'subtract',
          );
    } on Exception catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.creditInsufficientTopUp), backgroundColor: AppColors.secondary),
        );
      }
      rethrow;
    }
  }

  Future<void> _createCommission({
    required WidgetRef ref,
    required int? commissionUserId,
    required double cost,
    required String type,
    required String description,
    double? overrideCommissionAmount,
  }) async {
    if (commissionUserId == null) return;

    try {
      final commissionAmount = overrideCommissionAmount ?? CreditService.getAuthorCommission(cost);

      // 1. Create Commission
      await ref.read(commissionRepositoryProvider).create({
        "id_user": commissionUserId,
        "kredit": commissionAmount,
        "type": type,
        "keterangan": description,
        "created_at": DateTime.now().toIso8601String(),
      });

      // 2. Create Notification
      final userLocale = ref.read(localeProvider).value?.languageCode ?? 'id';
      final notif = NotificationMessageService.getCommissionNotification(
        type: type,
        locale: userLocale,
      );
      await ref.read(notificationRepositoryProvider).create({
        "user_id": commissionUserId,
        "type": "commission",
        "title": notif['title']!,
        "message": notif['message']!,
      });
    } catch (e) {
      debugPrint("Error creating commission: $e");
    }
  }

  Future<void> _removeWatermark(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    // Check credit
    final authNotifier = ref.read(authProvider.notifier);
    final currentCredit = ref.read(authProvider).value?.user?.kredit ?? 0.0;
    final cost = _creditCost('remove_watermark');

    if (currentCredit < cost) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.creditInsufficientTopUp), backgroundColor: AppColors.secondary),
        );

        // Redirect to top-up page after showing message
        await Future.delayed(const Duration(milliseconds: 500));
        if (context.mounted) {
          const TopUpRoute().push(context);
        }
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _progress = 0.5;
      _progressMessage = t.creditProcessing;
    });

    try {
      final profileRepo = ref.read(profileRepositoryProvider);

      // Deduct credit first (or after? usually before or transaction)
      // The prompt says "jika di klik tembak post /api/v1/profile/update-watermark".
      // It also says "butuh 10 token". Usually we call the generic update credit for deduction.

      // 1. Deduct Credit
      await authNotifier.updateCredit(
        amount: cost,
        description: 'remove watermark',
        repo: profileRepo, // This is fine as long as auth doesn't depend on credit usage directly
        // The error is CircularDependencyError. This usually happens in Riverpod when providers depend on each other cyclically.
        // Wait, AuthNotifier depends on Ref, but doesn't watch anything that depends on AuthNotifier.
        // The error likely comes from HOW updateCredit was called or if 'profileRepo' depends on Auth?
        // ProfileRepository depends on Dio (ApiClient), which depends on Auth (for interceptors).
        // AuthNotifier -> Repo -> Dio -> Auth (read) -> AuthNotifier?
        // Actually ApiClient reads Auth 'token' from storage or a non-watched provider.
      );

      // 2. Call API to remove watermark
      await profileRepo.updateWatermark({"watermark": false});

      // 3. Refresh profile/auth to update UI
      await authNotifier.refreshUserProfile();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.creditWatermarkRemoved), backgroundColor: AppColors.primary),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memproses: $e"), backgroundColor: AppColors.secondary),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Future<void> _handleCustomWatermarkFlow(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;

    // Pick Image directly
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);

    if (image == null) return; // User cancelled
    if (!context.mounted) return;

    // IMPORTANT: capture outer context BEFORE showModalBottomSheet
    // The builder's `context` is the inner sheet context and becomes unmounted after pop
    final outerContext = context;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Pilih Format Download",
              style: Theme.of(
                sheetContext,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Custom Logo: ${image.name}",
              style: Theme.of(
                sheetContext,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.neutral50),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext); // Close inner sheet only
                      // Use outerContext so credit/commission/notif calls still work
                        _generateAndDownloadPdf(
                        outerContext,
                        ref,
                        customWatermark: image,
                        overrideCost: 15.0,
                      );
                    },
                    icon: const Icon(PhosphorIconsFill.filePdf),
                    label: const Text("PDF"),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext); // Close inner sheet only
                      // Use outerContext so credit/commission/notif calls still work
                      _downloadMp4(outerContext, ref, customWatermark: image, overrideCost: 15.0);
                    },
                    icon: const Icon(PhosphorIconsFill.fileVideo),
                    label: const Text("Video"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextButton(onPressed: () => Navigator.pop(sheetContext), child: Text(t.commonClose)),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadMp4(
    BuildContext context,
    WidgetRef ref, {
    XFile? customWatermark,
    double? overrideCost,
  }) async {
    final t = AppLocalizations.of(context)!;
    if (widget.comicId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Data komik tidak ditemukan."),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }

    final comic = ref.read(comicDetailProvider(widget.comicId!)).value;
    final draft = ref.read(draftPanelsProvider(widget.comicId!)).value;
    final videoUrl = comic?.previewVideoUrl ?? draft?.previewVideoUrl;

    if (videoUrl == null || videoUrl.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.creditVideoNotAvailable), backgroundColor: AppColors.secondary),
        );
      }
      return;
    }

    // Check credit
    final currentCredit = ref.read(authProvider).value?.user?.kredit ?? 0.0;
    final cost = overrideCost ?? _creditCost('download_mp4');
    if (currentCredit < cost) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.creditInsufficientTopUp), backgroundColor: AppColors.secondary),
        );

        // Redirect to top-up page after showing message
        await Future.delayed(const Duration(milliseconds: 500));
        if (context.mounted) {
          const TopUpRoute().push(context);
        }
      }
      return;
    }

      // Android 10+: tidak perlu permission untuk menyimpan ke Downloads.

    // Keep screen on
    if (!kIsWeb) await WakelockPlus.enable();

    setState(() {
      _isLoading = true;
      _progress = 0.05; // Start small
      _progressMessage = t.creditDownloadingVideo;
    });

    // Simulate progress for smoothness
    Timer? simulationTimer;
    simulationTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (mounted) {
        setState(() {
          if (_progress < 0.85) {
            _progress += 0.01;
          }
        });
      } else {
        timer.cancel();
      }
    });

    try {
      // Use Dio directly for stream handling and better error resilience
      final dio = ref.read(apiClientProvider);

      // Create a new cancel token for this download
      _downloadCancelToken = CancelToken();

      Response<ResponseBody> response;
      if (customWatermark != null) {
        final formData = FormData.fromMap({
          'url': videoUrl,
          'watermark_image': MultipartFile.fromBytes(
            await customWatermark.readAsBytes(),
            filename: customWatermark.name,
          ),
        });

        response = await dio.post<ResponseBody>(
          '/api/v1/download/video',
          data: formData,
          options: Options(responseType: ResponseType.stream),
          cancelToken: _downloadCancelToken,
        );
      } else {
        // Backend endpoint only accepts POST with form data
        final formData = FormData.fromMap({'url': videoUrl});

        response = await dio.post<ResponseBody>(
          '/api/v1/download/video',
          data: formData,
          options: Options(responseType: ResponseType.stream),
          cancelToken: _downloadCancelToken,
        );
      }

      final stream = response.data?.stream;
      final contentLengthStr = response.headers.value(Headers.contentLengthHeader);
      final contentLength = int.tryParse(contentLengthStr ?? '-1') ?? -1;

      if (stream == null) throw Exception("No response stream");

      final List<int> bytes = [];
      int received = 0;

      try {
        await for (final chunk in stream) {
          bytes.addAll(chunk);
          received += chunk.length;

          if (contentLength > 0) {
            final realProgress = received / contentLength;
            // Blend real progress with simulated if needed, or just strict real progress
            // We want smooth updates.
            if (mounted) {
              setState(() {
                // If we have real progress, use it, but ensure we don't jump backwards too much
                // effectively jumping to > 0.85 when real progress takes over if it was slow.
                if (realProgress > _progress) {
                  _progress = realProgress;
                }
                _progressMessage = t.creditDownloadingProgress(
                  ((_progress) * 100).toStringAsFixed(0),
                );
              });
            }
          }
        }
      } catch (e) {
        // Handle "software caused connection abort" or similar network interruptions
        final isConnectionAbort =
            e.toString().contains("Software caused connection abort") ||
            e.toString().contains("Connection closed");

        if (bytes.isNotEmpty && isConnectionAbort) {
          debugPrint(
            "Warning: Download interrupted but proceeding with ${bytes.length} bytes. Error: $e",
          );
        } else {
          rethrow;
        }
      }

      simulationTimer.cancel(); // Stop simulation

      final videoBytes = bytes;

      if (mounted) {
        setState(() {
          _progress = 1.0;
          _progressMessage = t.creditProcessingTransaction;
        });
      }

      // Deduct credit BEFORE saving to prevent free downloads on transaction failure
      await _deductCredit(context, ref, cost, 'download mp4 komik', widget.authorId);

      // Give Commission to Author
      _createCommission(
        ref: ref,
        commissionUserId: widget.authorId,
        cost: cost,
        type: 'download',
        description: "Seseorang mendownload video komikmu. Yeay dapat komisi!",
      );

      // Save video file - platform specific
      final fileName =
          '${comic?.title ?? draft?.title ?? "video"}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final path = await _saveVideo(videoBytes, fileName);

      if (context.mounted) {
        final messenger = ScaffoldMessenger.of(context);
        final t = AppLocalizations.of(context)!;
        Navigator.of(context).pop(); // Close modal first
        _showSuccessSnackBarGlobal(messenger, t, path);
      }
    } catch (e) {
      // Don't show error if request was cancelled (e.g., widget disposed)
      if (e is DioException && e.type == DioExceptionType.cancel) {
        debugPrint('MP4 download cancelled');
        return;
      }

      if (context.mounted) {
        final t = AppLocalizations.of(context)!;
        String errorMessage = t.commonDownloadFailed(e.toString());
        if (e is DioException && e.response?.statusCode == 401) {
          errorMessage = t.creditSessionExpired;
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } finally {
      simulationTimer?.cancel();
      if (mounted) setState(() => _isLoading = false);
      if (!kIsWeb) await WakelockPlus.disable();
    }
  }

  Future<String?> _saveVideo(List<int> bytes, String fileName) async {
    final t = AppLocalizations.of(context)!;
    // Platform-specific save using conditional import
    return await saveVideoFile(
      Uint8List.fromList(bytes),
      fileName,
      notificationTitle: t.downloadCompleteTitle,
      notificationBody: t.creditDownloadSuccess,
    );
  }

  Future<String?> _savePdf(Uint8List pdfBytes, String fileName) async {
    final t = AppLocalizations.of(context)!;
    return await _savePdfWithLocalization(pdfBytes, fileName, t);
  }

  Future<String?> _savePdfWithLocalization(Uint8List pdfBytes, String fileName, AppLocalizations t) async {
    // Save directly to Downloads folder (mobile) or trigger browser download (web)
    return await saveVideoFile(
      pdfBytes,
      fileName,
      notificationTitle: t.downloadCompleteTitle,
      notificationBody: t.creditDownloadSuccess,
    );
  }

  void _showSuccessSnackBarGlobal(ScaffoldMessengerState messenger, AppLocalizations t, String? path) {
    debugPrint('[PDF] Showing success snackbar for path: $path');
    
    // Clear any existing snackbars
    messenger.clearSnackBars();

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(t.creditDownloadSuccess)),
          ],
        ),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        action: path != null && !kIsWeb ? SnackBarAction(
          label: "OK",
          textColor: Colors.white,
          onPressed: () {},
        ) : null,
      ),
    );
  }

  Future<void> _convertToHdAndDownload(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    if (widget.comicId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Data komik tidak ditemukan."),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _progress = 0.0;
      _progressMessage = t.commonProcessing;
    });

    _startMessageRotation(_getHdLoadingMessages(context));

    if (!kIsWeb) await WakelockPlus.enable();

    try {
      // Check credit first
      final currentCredit = ref.read(authProvider).value?.user?.kredit ?? 0.0;
      final cost = _creditCost('print_hd');
      if (currentCredit < cost) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.creditInsufficientTopUp), backgroundColor: AppColors.secondary),
        );

        // Redirect to top-up page after showing message
        await Future.delayed(const Duration(milliseconds: 500));
        if (context.mounted) {
          const TopUpRoute().push(context);
        }
        return;
      }

      // Android 10+: tidak perlu permission untuk menyimpan ke Downloads.

      // Get comic details
      final comicAsync = ref.read(comicDetailProvider(widget.comicId!));
      final comic = comicAsync.asData?.value;
      final draftAsync = ref.read(draftPanelsProvider(widget.comicId!));
      final draft = draftAsync.asData?.value;

      final panels = comic?.panels ?? draft?.panels;
      final title = comic?.title ?? draft?.title ?? "comic";

      if (panels == null || panels.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.creditPanelDataFailed), backgroundColor: AppColors.secondary),
        );
        return;
      }

      // Sort panels
      final sortedPanels = List.of(panels);
      sortedPanels.sort((a, b) {
        final pageComp = (a.pageNumber ?? 0).compareTo(b.pageNumber ?? 0);
        if (pageComp != 0) return pageComp;
        return (a.panelNumber ?? 0).compareTo(b.panelNumber ?? 0);
      });

      final logoData = await rootBundle.load('assets/images/mamastoria-large.png');
      final logoBytes = logoData.buffer.asUint8List();

      final imageUrls = List<String>.from(
        sortedPanels.where((panel) => panel.imageUrl != null).map((panel) => panel.imageUrl!),
      );

      if (imageUrls.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.creditNoImagesToDownload),
              backgroundColor: AppColors.secondary,
            ),
          );
        }
        return;
      }

      final service = ComicProcessingService();
      final pdfBytes = await service.generatePdf(
        imageUrls: imageUrls,
        hasWatermark: ref.read(authProvider).value?.user?.watermark ?? true,
        logoBytes: logoBytes,
        highQuality: true,
        onProgress: (p, msg) {
          if (mounted) {
            setState(() {
              _progress = p;
              _progressMessage = msg;
            });
          }
        },
        onDownloadMessage: (current, total) {
          return t.localeName == 'id'
              ? 'Mengunduh gambar $current dari $total...'
              : 'Downloading image $current of $total...';
        },
        onProcessMessage: (current, total) {
          return t.localeName == 'id'
              ? 'Meningkatkan kualitas gambar $current dari $total...'
              : 'Enhancing image $current of $total...';
        },
        compilingMessage: t.localeName == 'id' ? 'Menyusun PDF...' : 'Compiling PDF...',
      );

      if (context.mounted) {
        // Deduct credit only after success
        await _deductCredit(context, ref, cost, 'cetak komik HD', widget.authorId);

        // Give Commission to Author
        _createCommission(
          ref: ref,
          commissionUserId: widget.authorId,
          cost: cost,
          type: 'cetak',
          description: "Seseorang mencetak komik HD dari karyamu. Selamat!",
        );

        // Save/Download PDF directly to Downloads
        final path = await _savePdf(pdfBytes, '${title}_HD.pdf');

        if (context.mounted) {
          final messenger = ScaffoldMessenger.of(context);
          final t = AppLocalizations.of(context)!;
          Navigator.of(context).pop(); // Close modal first
          _showSuccessSnackBarGlobal(messenger, t, path);
        }
      }
    } catch (e) {
      if (context.mounted) {
        final t = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.commonDownloadFailed(e.toString())),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    } finally {
      _stopMessageRotation();
      if (mounted) setState(() => _isLoading = false);
      if (!kIsWeb) await WakelockPlus.disable();
    }
  }

  Future<void> _generateAndDownloadPdf(
    BuildContext context,
    WidgetRef ref, {
    XFile? customWatermark,
    double? overrideCost,
  }) async {
    final t = AppLocalizations.of(context)!;
    if (widget.comicId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Data komik tidak ditemukan."),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }

    // *** FIX: Capture messenger & localizations BEFORE any async gap ***
    // After any await, context may become unmounted (especially after long PDF generation).
    // By capturing these references upfront, we can always show snackbars regardless of mount state.
    final messenger = ScaffoldMessenger.of(context);
    final localT = AppLocalizations.of(context)!;

    setState(() {
      _isLoading = true;
      _progress = 0.0;
      _progressMessage = t.creditStartingPdfGeneration;
    });

    _startMessageRotation(_getStandardLoadingMessages(context));

    try {
      final currentCredit = ref.read(authProvider).value?.user?.kredit ?? 0.0;
      final cost = overrideCost ?? _creditCost('download_pdf');
      if (currentCredit < cost) {
        messenger.showSnackBar(
          SnackBar(content: Text(localT.creditInsufficientTopUp), backgroundColor: AppColors.secondary),
        );
        await Future.delayed(const Duration(milliseconds: 500));
        if (context.mounted) {
          const TopUpRoute().push(context);
        }
        return;
      }

      messenger.hideCurrentSnackBar();

      // Get comic details
      final comicAsync = ref.read(comicDetailProvider(widget.comicId!));
      final comic = comicAsync.asData?.value;
      final draftAsync = ref.read(draftPanelsProvider(widget.comicId!));
      final draft = draftAsync.asData?.value;

      final panels = comic?.panels ?? draft?.panels;
      final title = comic?.title ?? draft?.title ?? "comic";

      if (panels == null || panels.isEmpty) {
        messenger.showSnackBar(
          SnackBar(content: Text(localT.creditPanelDataFailed), backgroundColor: AppColors.secondary),
        );
        return;
      }

      // Sort panels
      final sortedPanels = List.of(panels);
      sortedPanels.sort((a, b) {
        final pageComp = (a.pageNumber ?? 0).compareTo(b.pageNumber ?? 0);
        if (pageComp != 0) return pageComp;
        return (a.panelNumber ?? 0).compareTo(b.panelNumber ?? 0);
      });

      Uint8List logoBytes;
      if (customWatermark != null) {
        logoBytes = await customWatermark.readAsBytes();
      } else {
        final logoData = await rootBundle.load('assets/images/mamastoria-large.png');
        logoBytes = logoData.buffer.asUint8List();
      }

      final imageUrls = List<String>.from(
        sortedPanels.where((panel) => panel.imageUrl != null).map((panel) => panel.imageUrl!),
      );

      if (imageUrls.isEmpty) {
        messenger.showSnackBar(
          SnackBar(content: Text(localT.commonNoPanelsToDownload), backgroundColor: AppColors.secondary),
        );
        return;
      }

      final service = ComicProcessingService();
      final pdfBytes = await service.generatePdf(
        imageUrls: imageUrls,
        hasWatermark: customWatermark != null
            ? true
            : (ref.read(authProvider).value?.user?.watermark ?? true),
        logoBytes: logoBytes,
        highQuality: false,
        onProgress: (p, msg) {
          if (mounted) {
            setState(() {
              _progress = p;
              _progressMessage = msg;
            });
          }
        },
        onDownloadMessage: (current, total) {
          return t.localeName == 'id'
              ? 'Mengunduh gambar $current dari $total...'
              : 'Downloading image $current of $total...';
        },
        onProcessMessage: (current, total) {
          return t.localeName == 'id'
              ? 'Meningkatkan kualitas gambar $current dari $total...'
              : 'Enhancing image $current of $total...';
        },
        compilingMessage: t.localeName == 'id' ? 'Menyusun PDF...' : 'Compiling PDF...',
      );

      debugPrint('[PDF] PDF generated: ${pdfBytes.length} bytes');

      // Deduct credit after success
      debugPrint('[PDF] Deducting credit: $cost for comicId=${widget.comicId}');
      await _deductCredit(context, ref, cost, 'download komik', widget.authorId);
      debugPrint('[PDF] Credit deducted successfully');

      // Give Commission to Author (fire and forget)
      _createCommission(
        ref: ref,
        commissionUserId: widget.authorId,
        cost: cost,
        type: 'download',
        description: "Seseorang mendownload PDF komikmu. Hore!",
      );
      debugPrint('[PDF] Commission done');

      // Save PDF to Downloads
      debugPrint('[PDF] Saving PDF as $title.pdf...');
      if (mounted) setState(() => _progressMessage = 'Menyimpan ke Downloads...');

      final path = await _savePdf(pdfBytes, '$title.pdf');
      debugPrint('[PDF] Save result path: $path');

      // Close modal first (if still mounted), then show snackbar via pre-captured messenger
      if (mounted) Navigator.of(context).pop();
      _showSuccessSnackBarGlobal(messenger, localT, path);

    } catch (e, stack) {
      debugPrint('[PDF] ERROR: $e');
      debugPrint('[PDF] Stack: $stack');
      String errorMsg = localT.commonDownloadFailed(e.toString());
      if (e is PlatformException) {
        errorMsg = "Native Error (${e.code}): ${e.message}";
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.secondary,
          duration: const Duration(seconds: 10),
        ),
      );
    } finally {
      _stopMessageRotation();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final readCost = _creditCost('read');
    final pdfCost = _creditCost('download_pdf');
    final mp4Cost = _creditCost('download_mp4');
    final watermarkCost = _creditCost('remove_watermark');
    final printHdCost = _creditCost('print_hd');
    final requestCost = _creditCost('request_comic');

    final asyncComic = ref.watch(comicDetailProvider(widget.comicId ?? 0));
    final comic = asyncComic.value;
    final videoUrl = comic?.previewVideoUrl;
    final hasVideo = videoUrl != null && videoUrl.isNotEmpty && videoUrl.startsWith('http');

    final items = [
      (
        icon: PhosphorIconsFill.playCircle,
        label: t.creditReadWatch,
        costLabel: "${CreditService.formatCredit(readCost)} Token",
        cost: readCost,
        onTap: hasVideo
            ? () async {
                if (widget.comicId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Komik tidak ditemukan."),
                      backgroundColor: AppColors.secondary,
                    ),
                  );
                  return;
                }
                // Reading deducts immediately as it opens
                try {
                  await _deductCredit(context, ref, readCost, 'baca komik', widget.authorId);

                  // Give Commission to Author
                  await _createCommission(
                    ref: ref,
                    commissionUserId: widget.authorId,
                    cost: readCost,
                    type: 'read',
                    description: "Seseorang membaca/memutar komikmu (via Layanan). Yeay!",
                  );

                  if (context.mounted) {
                    await ReadComicRoute(comicId: widget.comicId!).push(context);

                    // Helper to refresh view count when returning from reader
                    ref.invalidate(comicDetailProvider(widget.comicId!));
                  }
                } catch (e) {
                  // Error handled in _deductCredit
                }
              }
            : null,
        badge: null as String?,
      ),
      (
        icon: PhosphorIconsFill.filePdf,
        label: t.creditDownloadPdf,
        costLabel: "${CreditService.formatCredit(pdfCost)} Token",
        cost: pdfCost,
        onTap: () {
          _generateAndDownloadPdf(context, ref);
        },
        badge: null,
      ),
      (
        icon: PhosphorIconsFill.fileVideo, // Not requested but in original list
        label: t.creditDownloadMp4,
        costLabel: "${CreditService.formatCredit(mp4Cost)} Token",
        cost: mp4Cost,
        onTap: () {
          _downloadMp4(context, ref);
        },
        badge: null,
      ),

      (
        icon: PhosphorIconsFill.stamp,
        label: t.creditRemoveWatermark,
        costLabel: "${CreditService.formatCredit(watermarkCost)} Token",
        cost: watermarkCost,
        onTap: () {
          _handleCustomWatermarkFlow(context, ref);
        },
        badge: null,
      ),
      (
        icon: PhosphorIconsFill.printer,
        label: t.creditPrintHd,
        costLabel: "${CreditService.formatCredit(printHdCost)} Token",
        cost: printHdCost,
        onTap: () {
          _convertToHdAndDownload(context, ref);
        },
        badge: null,
      ),
      (
        icon: PhosphorIconsFill.microphone,
        label: "Alih Suara Personal/Premium",
        costLabel: "10K Token",
        cost: 10000.0,
        onTap: null, // Disabled
        badge: "Coming Soon",
      ),
      (
        icon: PhosphorIconsFill.bookOpen,
        label: t.creditPrintSouvenir,
        costLabel: "${CreditService.formatCredit(requestCost)} Token",
        cost: requestCost,
        onTap: () {
          // Try to get title from comicDetailProvider first, then fallback to draftPanelsProvider
          String? comicTitle;
          if (widget.comicId != null) {
            final comic = ref.read(comicDetailProvider(widget.comicId!)).value;
            comicTitle = comic?.title;

            // Fallback to draft if published comic title is not available
            if (comicTitle == null || comicTitle.isEmpty) {
              final draft = ref.read(draftPanelsProvider(widget.comicId!)).value;
              comicTitle = draft?.title;
            }
          }

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  ComicSouvenirOrderScreen(authorId: widget.authorId, comicTitle: comicTitle),
            ),
          );
        },
        badge: null,
      ),
    ];

    return PopScope(
      canPop: !_isLoading,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      // Padding removed from here to allow overlay to fill edges
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.neighbor,
              AppSpacing.neighbor,
              AppSpacing.neighbor,
              AppSpacing.neighbor + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.neutral20,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: _isLoading ? null : () => Navigator.pop(context),
                        child: PhosphorIcon(
                          PhosphorIconsBold.x,
                          size: 24,
                          color: _isLoading ? AppColors.neutral20 : AppColors.neutral50,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.neighbor),

                authState.when(
                  data: (auth) {
                    final credit = auth.user?.kredit ?? 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.neighbor),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary5,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.neutral10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.creditCurrentBalance,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.neutral50,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      PhosphorIconsFill.coin,
                                      color: AppColors.quarternary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${CreditService.formatCredit(credit)} Token",
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.neutral,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            FilledButton(
                              onPressed: () {
                                if (!mounted) return;
                                // Use router to navigate, let it handle the stack
                                Navigator.of(context).pop();
                                Future.delayed(Duration.zero, () {
                                  const TopUpRoute().push(context);
                                });
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(t.creditTopUp),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  error: (error, stack) => const SizedBox.shrink(),
                  loading: () => const Center(child: CircularProgressIndicator()),
                ),

                Text(
                  t.creditUsageTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.neutral,
                  ),
                ),
                const SizedBox(height: AppSpacing.neighbor),
                Text(
                  t.creditUsageSubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.neutral50),
                ),
                const SizedBox(height: AppSpacing.neighbor),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary5,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.neutral10.withOpacity(0.5)),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, thickness: 0.5, color: AppColors.neutral10),
                    itemBuilder: (context, index) {
                      final item = items[index];

                      final isDisabled = item.onTap == null;

                      return InkWell(
                        onTap: (_isLoading || isDisabled) ? null : item.onTap,
                        child: Container(
                          color: isDisabled ? AppColors.neutral10 : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.neighbor,
                              vertical: AppSpacing.friend,
                            ),
                            child: Row(
                              children: [
                                Icon(item.icon, color: AppColors.primary80, size: 28),
                                const SizedBox(width: AppSpacing.neighbor),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.label,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: AppColors.neutral,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (item.badge != null) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.secondary,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            item.badge!,
                                            style: theme.textTheme.labelSmall?.copyWith(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Text(
                                  item.costLabel,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.primary70,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.neighbor),
              ],
            ),
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 200,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Text(
                              "${(_progress * 100).toInt()}%",
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: _progress,
                              backgroundColor: AppColors.neutral10,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _progressMessage,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.neutral70,
                              ),
                            ),
                            if (_rotatingMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _rotatingMessage!,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.primary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
}
