import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Red banner shown when Firebase could not start.
class FirebaseWarning extends StatelessWidget {
  const FirebaseWarning({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFDE8EB),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      child: Text(
        'Firebase is not connected, so routes are only kept temporarily.\n$message',
        style: const TextStyle(color: AppColors.red, fontSize: 12),
      ),
    );
  }
}
