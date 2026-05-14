import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class ResultFieldTile extends StatelessWidget {
  const ResultFieldTile({
    required this.label,
    required this.value,
    this.icon,
    super.key,
  });

  final String label;
  final String? value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final displayValue = (value == null || value!.trim().isEmpty)
        ? AppConstants.unknownValue
        : value!;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: icon == null ? null : Icon(icon),
      title: Text(label),
      subtitle: SelectableText(
        displayValue,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
