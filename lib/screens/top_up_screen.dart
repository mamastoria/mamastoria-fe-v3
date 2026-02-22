import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/widgets/organisms/top_up_section.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class TopUpScreen extends ConsumerStatefulWidget {
  const TopUpScreen({super.key, this.selectedPackageId});

  final int? selectedPackageId;

  @override
  ConsumerState<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends ConsumerState<TopUpScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Top Up Token", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(PhosphorIconsRegular.arrowLeft),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: TopUpSection(selectedPackageId: widget.selectedPackageId),
    );
  }
}
