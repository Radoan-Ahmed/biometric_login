import 'package:flutter/material.dart';
import 'num_pad_key.dart';

class NumPad extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onDelete;
  final VoidCallback? onBiometric;
  final bool showBiometric;

  const NumPad({
    super.key,
    required this.onKeyPressed,
    required this.onDelete,
    this.onBiometric,
    this.showBiometric = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: 18),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: 18),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: 18),
        _buildBottomRow(),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys
          .map((k) => NumPadKey(label: k, onTap: () => onKeyPressed(k)))
          .toList(),
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Left: biometric or empty
        if (showBiometric && onBiometric != null)
          NumPadKey(
            isSpecial: true,
            onTap: onBiometric,
            child: const Icon(
              Icons.fingerprint,
              color: Colors.white,
              size: 34,
            ),
          )
        else
          const SizedBox(width: 70, height: 70),

        NumPadKey(label: '0', onTap: () => onKeyPressed('0')),

        // Right: backspace
        NumPadKey(
          isSpecial: true,
          onTap: onDelete,
          child: const Icon(
            Icons.backspace_outlined,
            color: Colors.white,
            size: 26,
          ),
        ),
      ],
    );
  }
}
