import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class RawOcrDebugView extends StatelessWidget {
  const RawOcrDebugView({required this.rawText, super.key});

  final String rawText;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode || rawText.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: const Text('Raw OCR text'),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SelectableText(rawText.trim()),
        ),
      ],
    );
  }
}
