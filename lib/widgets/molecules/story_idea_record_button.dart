import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/breakpoints.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/utils/dialog_utils.dart';
import 'package:mama_story_flutter/models/comics/comic_story_summary.dart';
import 'package:mama_story_flutter/widgets/atoms/recording_wave.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart';

class StoryIdeaRecordButton extends StatefulWidget {
  const StoryIdeaRecordButton({super.key, this.onDoneRecorded, this.size});

  final ValueChanged<TranscribeStoryIdeaData>? onDoneRecorded;
  final double? size;

  @override
  State<StoryIdeaRecordButton> createState() => _StoryIdeaRecordButtonState();
}

class _StoryIdeaRecordButtonState extends State<StoryIdeaRecordButton> {
  final SpeechToText _speechToText = SpeechToText();
  final ValueNotifier<bool> _isListening = ValueNotifier(false);
  final ValueNotifier<bool> _isStopping = ValueNotifier(false);
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    try {
      await _speechToText.initialize(
        onError: (error) => debugPrint('STT Error: $error'),
        onStatus: (status) => debugPrint('STT Status: $status'),
      );
    } catch (e) {
      debugPrint("STT Initialize Error: $e");
    }
  }

  @override
  void dispose() {
    _isListening.dispose();
    _isStopping.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message, textAlign: TextAlign.center)));
    }
  }

  Future<void> _startListening() async {
    bool available = await _speechToText.initialize();
    if (available) {
      _isListening.value = true;
      _isStopping.value = false;
      _lastWords = '';

      await _speechToText.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
        },
        localeId: "id_ID", // Default to Indonesian
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      );

      // Show the dialog while listening
      if (!mounted) return;
      _showListeningDialog();
    } else {
      _showError("Penangkap suara tidak tersedia");
    }
  }

  Future<void> _stopListening() async {
    if (_isStopping.value) return;

    _isStopping.value = true;

    // Wait for a few seconds to ensure the final words are captured
    await Future.delayed(const Duration(milliseconds: 1500));

    await _speechToText.stop();
    _isListening.value = false;
    _isStopping.value = false;

    if (mounted) {
      DialogUtils.close(context);
    }

    if (_lastWords.isNotEmpty) {
      widget.onDoneRecorded?.call(TranscribeStoryIdeaData(storyIdeaText: _lastWords));
    }
  }

  Future<bool> _handleGranted() async {
    // Check permission status
    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }

    if (status.isPermanentlyDenied && mounted) {
      _showPermissionDialog();
      return false;
    }

    return status.isGranted;
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog.adaptive(
          title: const Text('Izin Ditolak'),
          content: const Text("Silahkan izinkan mikrofon secara manual di pengaturan"),
          actions: [
            TextButton(
              style: theme.textButtonStyles.neutral,
              onPressed: () => DialogUtils.close(context),
              child: const Text('Tutup'),
            ),
            TextButton(
              style: theme.textButtonStyles.neutral,
              onPressed: () async {
                await openAppSettings();
                if (context.mounted) DialogUtils.close(context);
              },
              child: const Text("Pengaturan"),
            ),
          ],
        );
      },
    );
  }

  void _showListeningDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          child: Container(
            height: Breakpoints.xs * 0.75,
            padding: const EdgeInsets.all(AppSpacing.padding),
            child: ValueListenableBuilder<bool>(
              valueListenable: _isStopping,
              builder: (context, isStopping, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isStopping ? "Menyelesaikan..." : "Mendengarkan...",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.friend),
                    const Expanded(child: Center(child: RecordingWave())),
                    const SizedBox(height: AppSpacing.friend),
                    if (isStopping)
                      const SizedBox(
                        height: FontSize.xxxxl,
                        width: FontSize.xxxxl,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    else
                      IconButton(
                        onPressed: () => _stopListening(),
                        iconSize: FontSize.xxxxl,
                        icon: const PhosphorIcon(PhosphorIconsBold.stopCircle, color: Colors.red),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _handleRecordPressed() async {
    final granted = await _handleGranted();
    if (!granted) return;

    if (_speechToText.isListening) {
      await _stopListening();
    } else {
      await _startListening();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return IconButton(
      onPressed: _handleRecordPressed,
      style: IconButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.surface,
      ),
      iconSize: widget.size ?? 20,
      icon: const PhosphorIcon(PhosphorIconsFill.microphone),
    );
  }
}
