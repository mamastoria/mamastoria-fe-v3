import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:mama_story_flutter/core/constants/colors.dart';

class NumberCounterField extends StatefulWidget {
  const NumberCounterField({
    super.key,
    this.controller,
    this.min = 0,
    this.max = 50,
    this.defaultValue = 0,
  });

  final TextEditingController? controller;
  final int defaultValue;
  final int min;
  final int max;

  @override
  State<NumberCounterField> createState() => _NumberCounterFieldState();
}

class _NumberCounterFieldState extends State<NumberCounterField> {
  late TextEditingController _controller;

  late int _value;

  @override
  void initState() {
    _value = widget.defaultValue;

    _controller = widget.controller ?? TextEditingController();
    _controller.text = _value.toString();

    super.initState();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();

    super.dispose();
  }

  void _notify(int step) {
    if ((step < 0 && _value <= widget.min) || (step > 0 && _value >= widget.max)) return;

    final newVal = (_value + step).clamp(widget.min, widget.max);

    setState(() {
      _value = newVal;

      _controller.text = _value.round().toString();
      _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.neutral20),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildButton(
            icon: PhosphorIconsBold.minus,
            onTap: _value <= widget.min ? null : () => _notify(-1),
          ),
          SizedBox(
            width: 60,
            child: Text(
              _controller.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AppColors.neutral,
              ),
            ),
          ),
          _buildButton(
            icon: PhosphorIconsBold.plus,
            onTap: _value >= widget.max ? null : () => _notify(1),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({required IconData icon, VoidCallback? onTap}) {
    final bool isDisabled = onTap == null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDisabled ? AppColors.neutral10 : AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: isDisabled ? AppColors.neutral40 : Colors.white, size: 20),
        ),
      ),
    );
  }
}
