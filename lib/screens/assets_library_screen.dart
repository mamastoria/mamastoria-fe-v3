import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:mama_story_flutter/widgets/organisms/assets_library.dart';

class AssetsLibraryScreen extends StatelessWidget {
  const AssetsLibraryScreen({super.key, required this.label, required this.path});

  final String label;
  final MasterPath path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Pustaka $label"),
        surfaceTintColor: Colors.transparent,
        backgroundColor: theme.colorScheme.surface,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
          child: AssetsLibrary(label: label, path: path),
        ),
      ),
    );
  }
}
