import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';

class RecordingWave extends StatefulWidget {
  const RecordingWave({super.key});

  @override
  State<RecordingWave> createState() => _RecordingWaveWidgetState();
}

class _RecordingWaveWidgetState extends State<RecordingWave> {
  final double _height = FontSize.xxl;
  final List<double> _heights = [0.05, 0.07, 0.1, 0.07, 0.05, 0.07, 0.1];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAnimating();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAnimating() {
    _timer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      setState(() {
        // This is a simple way to rotate the list, creating a wave effect.
        _heights.add(_heights.removeAt(0));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _heights.map((height) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 8,
            height: (_height * 10) * (height),
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: ColorScheme.of(context).secondary,
              borderRadius: BorderRadius.circular(50),
            ),
          );
        }).toList(),
      ),
    );
  }
}
