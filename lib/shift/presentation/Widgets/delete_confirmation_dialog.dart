import 'package:flutter/material.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  final String shiftName;

  const DeleteConfirmationDialog({
    super.key,
    required this.shiftName,
  });

  static Future<bool> show({
    required BuildContext context,
    required String shiftName,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return DeleteConfirmationDialog(
          shiftName: shiftName,
        );
      },
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      titlePadding: const EdgeInsets.fromLTRB(
        24,
        24,
        24,
        0,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        24,
        16,
        24,
        12,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16,
      ),
      title: const Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xffffebee),
            child: Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Delete Shift',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        'Are you sure you want to delete "$shiftName"? '
            'This action cannot be undone.',
        style: const TextStyle(
          fontSize: 15,
          height: 1.5,
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context, true);
          },
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete'),
        ),
      ],
    );
  }
}