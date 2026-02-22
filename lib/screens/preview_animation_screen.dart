import 'dart:convert';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:video_player/video_player.dart';

class PreviewAnimationScreen extends StatefulWidget {
  const PreviewAnimationScreen({super.key, required PreviewVideoData videoData}) : data = videoData;

  final PreviewVideoData data;

  @override
  State<PreviewAnimationScreen> createState() => _PreviewAnimationScreenState();
}

class _PreviewAnimationScreenState extends State<PreviewAnimationScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  static const Map<String, String> languageCodes = {
    'Indonesia': 'id',
    'English': 'en',
    'Malaysia': 'ms',
    'Arab': 'ar',
    'Jepang': 'ja',
    'Mandarin': 'zh',
  };

  Map<String, String> _availableSubtitles = {};
  bool _isLoadingSubtitles = false;
  String? _generatingLangCode;

  List<SubtitleItem> _subtitleItems = [];

  @override
  void initState() {
    super.initState();
    _initializePlayerAndSubtitles();
  }

  Future<void> _initializePlayerAndSubtitles() async {
    // First, fetch available subtitles
    await _fetchAvailableSubtitles();
    
    // Then initialize the player
    await _initializePlayer();
    
    // Finally, load default subtitle if available
    if (_availableSubtitles.containsKey('en')) {
      await _changeSubtitle(apiUrl: _availableSubtitles['en']!, label: 'English');
    }
  }

  Future<void> _fetchAvailableSubtitles() async {
    if (!mounted) return;
    setState(() => _isLoadingSubtitles = true);
    try {
      final response = await http.get(
        Uri.parse('${Env.baseUrl}api/v1/comics/${widget.data.comicId}/subtitles-list'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data.containsKey('available_languages')) {
          final List<dynamic> langs = data['available_languages'];
          final Map<String, String> newMap = {};
          
          for (var lang in langs) {
            if (lang is String) {
              // Store the API URL that allows us to fetch the VTT url later
              newMap[lang] = '${Env.baseUrl}api/v1/comics/${widget.data.comicId}/subtitle?lang=$lang';
            }
          }
          
          setState(() {
            _availableSubtitles = newMap;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching subtitles list: $e');
    } finally {
      if (mounted) setState(() => _isLoadingSubtitles = false);
    }
  }

  Future<void> _changeSubtitle({String? apiUrl, String? directUrl, String? label}) async {
    if (!mounted) return;

    String? vttContent;

    if (directUrl != null) {
      vttContent = await _fetchVttRaw(directUrl);
    } else if (apiUrl != null) {
      vttContent = await _loadCaptionsFromApiRaw(apiUrl);
    }

    if (vttContent != null) {
      final parsed = _parseVTT(vttContent);
      setState(() {
        _subtitleItems = parsed;
      });
    } else {
      setState(() {
        _subtitleItems = [];
      });
    }

    if (label != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subtitle changed to $label')),
      );
    }
  }

  Future<String?> _fetchVttRaw(String vttUrl) async {
    try {
      final vttResponse = await http.get(Uri.parse(vttUrl));
      if (vttResponse.statusCode == 200) {
        // Use utf8.decode to avoid mojibake for non-Latin scripts (Arabic, Japanese, Mandarin)
        // Dart http package falls back to Latin-1 when charset is missing from response header
        return utf8.decode(vttResponse.bodyBytes);
      }
    } catch (e) {
      debugPrint('Error fetching VTT direct: $e');
    }
    return null;
  }

  Future<String?> _loadCaptionsFromApiRaw(String apiUrl) async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['ok'] == true && data['subtitle_url'] != null) {
          final vttUrl = data['subtitle_url'];
          await _fetchAvailableSubtitles(); // Refresh list after generation
          return _fetchVttRaw(vttUrl);
        }
      }
    } catch (e) {
      debugPrint('Error loading captions from API: $e');
    }
    return null;
  }

  List<SubtitleItem> _parseVTT(String content) {
    final List<SubtitleItem> items = [];
    final lines = const LineSplitter().convert(content);
    
    debugPrint('=== Starting VTT Parse ===');
    debugPrint('Total lines: ${lines.length}');
    
    // VTT parser that handles:
    // WEBVTT
    // 
    // 1 (optional cue identifier)
    // 00:00:00.000 --> 00:00:02.000
    // text line 1
    // text line 2
    // (blank line)
    
    final regex = RegExp(r'((?:\d{2}:)?\d{2}:\d{2}[\.,]\d{3})\s-->\s((?:\d{2}:)?\d{2}:\d{2}[\.,]\d{3})');
    
    for (int i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        
        // Skip WEBVTT header and empty lines
        if (line.isEmpty || line == 'WEBVTT') continue;
        
        // Skip cue identifiers (usually just numbers)
        if (RegExp(r'^\d+$').hasMatch(line)) continue;
        
        final match = regex.firstMatch(line);
        if (match != null) {
            final startStr = match.group(1)!;
            final endStr = match.group(2)!;
            final start = _parseDuration(startStr);
            final end = _parseDuration(endStr);
            
            // Get text (next line(s) until blank line or next timestamp)
            final StringBuffer textBuffer = StringBuffer();
            int j = i + 1;
            while (j < lines.length) {
                final textLine = lines[j].trim();
                
                // Stop at empty line
                if (textLine.isEmpty) {
                   break;
                }
                
                // Stop if we hit another timestamp
                if (regex.hasMatch(textLine)) {
                  break;
                }
                
                // Stop if we hit a cue identifier followed by timestamp
                if (RegExp(r'^\d+$').hasMatch(textLine) && j + 1 < lines.length && regex.hasMatch(lines[j + 1])) {
                  break;
                }
                
                if (textBuffer.isNotEmpty) textBuffer.write('\n');
                textBuffer.write(textLine);
                j++;
            }
            
            if (textBuffer.isNotEmpty) {
                final subtitle = SubtitleItem(start: start, end: end, text: textBuffer.toString());
                items.add(subtitle);
                debugPrint('Parsed subtitle #${items.length}: ${start.inMilliseconds}ms -> ${end.inMilliseconds}ms | ${textBuffer.toString().substring(0, textBuffer.length > 50 ? 50 : textBuffer.length)}...');
            }
            
            // Skip parsed lines
            i = j - 1; 
        }
    }
    
    debugPrint('=== Finished VTT Parse: ${items.length} subtitles ===');
    return items;
  }
  
  Duration _parseDuration(String s) {
      // s format: HH:MM:SS.mmm or MM:SS.mmm
      // Replace comma with dot if needed
      s = s.replaceAll(',', '.');
      final parts = s.split(':');
      
      int hours = 0;
      int minutes = 0;
      double seconds = 0;
      
      if (parts.length == 3) {
          hours = int.parse(parts[0]);
          minutes = int.parse(parts[1]);
          seconds = double.parse(parts[2]);
      } else if (parts.length == 2) {
          minutes = int.parse(parts[0]);
          seconds = double.parse(parts[1]);
      }
      
      final milliseconds = (seconds * 1000).round();
      return Duration(hours: hours, minutes: minutes, milliseconds: milliseconds);
  }

  Future<void> _initializePlayer() async {
    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(widget.data.videoUrl),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );

    await _videoPlayerController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: true,
      allowFullScreen: true,
      fullScreenByDefault: false,
      showOptions: false,
      // Hide built-in subtitles to avoid duplication with our custom overlay
      subtitleBuilder: (context, subtitle) => const SizedBox.shrink(),
      materialProgressColors: ChewieProgressColors(
        playedColor: AppColors.secondary,
        handleColor: AppColors.secondary,
        bufferedColor: AppColors.shimmerBase,
      ),
    );

    setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized = _chewieController != null && _chewieController!.videoPlayerController.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Pemutar Video (Full Screen)
          Center(
            child: isInitialized
                ? AspectRatio(
                    aspectRatio: _chewieController!.videoPlayerController.value.aspectRatio,
                    child: Chewie(controller: _chewieController!),
                  )
                : const CircularProgressIndicator(color: AppColors.secondary),
          ),

          // 2. Translucent Bottom Shadow for Readability
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 200,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withValues(alpha: 0.9), Colors.transparent],
                ),
              ),
            ),
          ),

          // 3. Cinematic Subtitle Overlay (Driven by VTT)
          if (isInitialized)
            Positioned(
              bottom: 60,
              left: 24,
              right: 24,
              child: ValueListenableBuilder(
                valueListenable: _videoPlayerController,
                builder: (context, VideoPlayerValue value, child) {
                  final position = value.position;
                  
                  // Find subtitle that should be displayed at current position
                  // Using standard VTT behavior: start <= position < end
                  final currentSubtitle = _subtitleItems.firstWhere(
                    (item) => position >= item.start && position < item.end,
                    orElse: () => const SubtitleItem(start: Duration.zero, end: Duration.zero, text: ''),
                  );
                  
                  final activeText = currentSubtitle.text;
                  
                  // Debug logging (optional - can be removed in production)
                  if (activeText.isNotEmpty) {
                    debugPrint('Showing subtitle at ${position.inMilliseconds}ms: $activeText');
                  }
                  
                  if (activeText.isEmpty) return const SizedBox.shrink();

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Subtitle Card
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Text(
                          activeText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            height: 1.4,
                            shadows: [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(2, 2))],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          // 4. Custom App Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        widget.data.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: _isLoadingSubtitles
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.translate, color: Colors.white),
                      onPressed: _isLoadingSubtitles ? null : () => _showSubtitleSelection(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _forceRegenerateSubtitle(String langCode) async {
    final apiUrl =
        '${Env.baseUrl}api/v1/comics/${widget.data.comicId}/subtitle?lang=$langCode&force=true';
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // data can be {'ok': true, ...}
        if (data is Map && data['ok'] == true) {
          
          // 1. Refresh global list so we get the new VTT URL if changed (though likely same URL, but maybe content changed)
          await _fetchAvailableSubtitles();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Subtitle regenerated successfully. Tap to select.')),
            );
          }
        } else {
             // If service returns 200 but ok=false
             throw Exception(data['message'] ?? 'Unknown error');
        }
      } else {
        // HTTP 500 or other errors
        throw Exception('HTTP Error ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Force regeneration error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to regenerate: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSubtitleSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: Text(
                      'Pilih Bahasa Subtitle',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.subtitles_off),
                        title: const Text('Nonaktifkan Subtitle'),
                        onTap: () {
                          Navigator.pop(context);
                          _changeSubtitle(apiUrl: null, label: 'Off');
                        },
                      ),
                      const Divider(height: 1),
                      ...languageCodes.keys.map((language) {
                        final langCode = languageCodes[language]!;
                        final vttUrl = _availableSubtitles[langCode];
                        final isExisting = vttUrl != null;
                        final isGenerating = _generatingLangCode == langCode;

                        return ListTile(
                          title: Text(language),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isGenerating)
                                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              else if (isExisting) ...[
                                IconButton(
                                  icon: const Icon(Icons.refresh, color: Colors.blue),
                                  tooltip: 'Force Regenerate',
                                  onPressed: () async {
                                    setModalState(() => _generatingLangCode = langCode);
                                    
                                    await _forceRegenerateSubtitle(langCode);
                                    
                                    if (context.mounted) {
                                      setModalState(() => _generatingLangCode = null);
                                    }
                                  },
                                ),
                                const Icon(Icons.check, color: Colors.green),
                              ],
                            ],
                          ),
                          onTap: isGenerating
                              ? null
                              : () async {
                                  if (isExisting) {
                                    Navigator.pop(context);
                                    _changeSubtitle(apiUrl: vttUrl, label: language);
                                  } else {
                                    // Generating flow
                                    setModalState(() => _generatingLangCode = langCode);
                                    final apiUrl =
                                        '${Env.baseUrl}api/v1/comics/${widget.data.comicId}/subtitle?lang=$langCode';

                                    // Call API and update list when done
                                    await _changeSubtitle(apiUrl: apiUrl, label: language);
                                    
                                    if (context.mounted) {
                                      setModalState(() => _generatingLangCode = null);
                                      Navigator.pop(context); // Close after generation and apply
                                    }
                                  }
                                },
                        );
                      }),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }
}

class SubtitleItem {
  final Duration start;
  final Duration end;
  final String text;

  const SubtitleItem({required this.start, required this.end, required this.text});
}
