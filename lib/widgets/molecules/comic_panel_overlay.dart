import 'package:flutter/material.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';

class ComicPanelWithOverlay extends StatelessWidget {
  final ComicPanel panel;
  final bool showWatermark;

  const ComicPanelWithOverlay({super.key, required this.panel, required this.showWatermark});

  @override
  Widget build(BuildContext context) {
    // Only show the image - narration and dialogues are already rendered in the AI-generated image
    if (panel.imageUrl != null) {
      return Stack(
        fit: StackFit.passthrough,
        children: [
          LoadingImageNetwork(
            panel.imageUrl!,
            fit: BoxFit.fitWidth,
            width: double.infinity,
            height: null, // Auto-height based on width (aspect ratio)
          ),
          if (showWatermark)
            const Positioned(
              bottom: 120,
              right: 20,
              child: Opacity(
                opacity: 0.8,
                child: Image(
                  image: AssetImage('assets/images/mamastoria-large.png'),
                  width: 80,
                ),
              ),
            ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
