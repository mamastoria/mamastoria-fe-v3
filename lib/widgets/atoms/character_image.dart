import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';

class CharacterImage extends StatelessWidget {
  const CharacterImage({super.key, this.isSelected = false, required this.character});

  static const ratio = 723 / 965;

  final bool isSelected;
  final Master character;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
        borderRadius: BorderRadiusGeometry.circular(RadiusSize.sm),
      ),
      child: LoadingImageNetwork(character.imageUrl, radius: RadiusSize.sm - 2),
    );
  }
}
