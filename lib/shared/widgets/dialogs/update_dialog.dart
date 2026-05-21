import 'package:flutter/material.dart';

class UpdateDialog extends StatelessWidget {
  // final String currentVersion;
  final String latestVersion;
  final String whatsNew;
  final bool isForceUpdate;
  final VoidCallback onUpdate;

  const UpdateDialog({
    super.key,
    // required this.currentVersion,
    required this.latestVersion,
    required this.whatsNew,
    required this.isForceUpdate,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !isForceUpdate,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Update Available'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text('Current Version: $currentVersion'),
            const SizedBox(height: 8),
            Text('Latest Version: $latestVersion'),
            const SizedBox(height: 16),
            const Text(
              'What\'s New:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(whatsNew),
          ],
        ),
        actions: [
          if (!isForceUpdate)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Later'),
            ),
          ElevatedButton(onPressed: onUpdate, child: const Text('Update Now')),
        ],
      ),
    );
  }
}
